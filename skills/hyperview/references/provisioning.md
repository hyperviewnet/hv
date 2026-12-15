# Provisioning new VMs

`hv` drives systems that already run the **HyperView server**. It does not
create VMs. Create them with the infrastructure tool you already use
(OpenTofu/Terraform, `gcloud`, `aws`, `az`, …) and hand that tool the
HyperView server install command from `hv`. The install command installs the
HyperView server on the VM — not `hv`, the CLI you are running.

## 1. Pick the installation key

An installation key decides who owns the systems installed with it and which
folder they land in. List the keys this API key may use — by default only
those in scope; `--all` adds the rest:

```sh
hv provision keys
hv provision keys --all
```

```
NAME           FOLDER           OWNER   IN SCOPE  LAST INSTALL            UUID
QA acceptance  QA / Acceptance  Dana Q  yes       failed packages 3m ago  0b6d4a8e-…
```

- With one in-scope key, `hv provision install-command` uses it; with several
  it lists them and exits 1 — pass `--key <name|uuid>`. It counts in-scope keys
  only and never picks for you.
- **IN SCOPE** says whether systems installed with that key will be reachable
  by this API key; without `--all` every row reads `yes`. A `no` row means you
  would install a system you cannot see: use a key you own, or ask an admin to
  add a folders rule covering that folder to your API key. `--key` still takes
  an out-of-scope key, and `install-command` then warns on stderr (`in_scope`
  in `--json`).
- Keys an admin has not allowed automation to use are not listed. Asking for
  one by name exits 3; the message says an admin can enable it.
- No in-scope key exits 5. When reachable keys are out of scope, the message
  counts them and points at `hv provision keys --all`; with no key at all, an
  admin has to create one, or enable "automation allowed" on an existing key.
- **LAST INSTALL** is the newest installer run reported with the key (or a
  token minted for it): `failed packages 3m ago`, `registered 2h ago`,
  `started 1m ago`, or `-`. See [Install reports](#install-reports).
- **On a cloud VM, the key's video driver mode must be unset or VIRTUAL.**
  HARDWARE installs no virtual display (`--video 0`), so `hv desktop login`
  cannot create a session on a headless VM. Ask an admin to change the key
  rather than installing with it.

## 2. Mint a token and install at first boot

`hv provision install-command` mints a **provisioning token** every time it
runs and prints the install command around it. The token's install URL works
for `--ttl` (default `1h`, `5m`–`720h`) and for `--installs` systems (default
1, up to 500), then stops; an install counts when the system registers. One
token per run. An IaC template that outlives one run (a launch template, an
autoscaling group) needs a token sized for it — raise `--ttl` and `--installs`
— or a fresh token per apply. `--label <text>` names it in the token list.

For a throwaway VM, add **`--ephemeral <duration>`** (`5m`–`720h`): the console
retires each system the token registers once it has been offline that long, so
a destroyed VM cleans itself up. Prefer it whenever the VM won't outlive the
task.

Whenever the provider supports startup data (cloud-init, `user_data`,
`custom_data`, metadata `startup-script`), put the install command there. The
system then registers itself without anyone logging in.

```sh
hv provision install-command --os linux --ephemeral 2h --format cloud-init   # #cloud-config block
hv provision install-command --os linux                       # curl ... | sudo bash
hv provision install-command --os windows --installs 3        # PowerShell one-liner (run elevated)
hv provision install-command --os macos                       # curl ... | sudo bash
hv provision install-command --os linux --format url          # just the URL
```

stdout carries only the requested text, so `$(…)` or a redirect captures it.
One line on stderr names the token:

```
token 7c1e2f30: 1 install, expires in 60m, retires systems after 2h offline — list with 'hv provision tokens', revoke with 'hv provision revoke 7c1e2f30-…'
```

Keep the token uuid: `hv systems wait --token` and `hv systems retire --token`
take it. With `--json` it is `data.token.uuid` (the mint response plus
`selected_os` and `text`). `--dry-run` prints the POST and its body.

A cloud-init example, written to a file and handed to the provider:

```sh
hv provision install-command --os linux --ephemeral 2h --format cloud-init > user-data.yaml
gcloud compute instances create qa-vm-1 --image-family=ubuntu-2204-lts \
    --image-project=ubuntu-os-cloud --metadata-from-file=user-data=user-data.yaml
```

```yaml
#cloud-config
package_update: true
runcmd:
  - curl -fsSL "https://<console>/api/systems/install/t/<token>/linux" | sudo bash
```

`package_update: true` is there because the installer apt-installs its X and
audio packages, which fails on a stock cloud image until the package index is
refreshed. For a headless VM you will drive, add a desktop user too — see
[Headless cloud VMs](#headless-cloud-vms).

`--format cloud-init` is Linux-only. Windows startup data differs per
provider: AWS wraps PowerShell in `<powershell>…</powershell>` user data,
Azure runs it through a custom script extension. For macOS, run the bash
one-liner as root from the provider's first-boot script. Take the
`--format command` one-liner and put it inside whatever your provider runs at
first boot.

**The install URL is a credential** until the token is spent or expired.
Anyone holding it can register systems into this account. Keep it in the VM's
startup data (or a secret store), not in chat transcripts, tickets or logs,
and don't echo it back to the user.

```sh
hv provision tokens            # tokens that can still install, with their systems
hv provision tokens --all      # spent, expired and revoked ones too
hv provision revoke <uuid>     # stop an unspent token; its systems are untouched
```

## 3. Fallback: no startup data

When the provider or image offers no startup data:

1. Provision the VM with your tool and wait until it is reachable.
2. Connect with SSH (Linux/macOS) or WinRM/PowerShell remoting (Windows) —
   the access your infrastructure tool already set up.
3. On a stock Linux image run `sudo apt-get update` first, then the same
   `hv provision install-command --os <os>` output there, as root or an
   elevated PowerShell.
4. Disconnect and continue through `hv` only.

## 4. Wait for registration, then drive it

```sh
hv systems wait --token <token-uuid> --online --timeout 10m
hv systems wait --ip <vm-ip> --online --timeout 10m   # without the token uuid
hv session start <system-uuid> --task "QA run on the new VM" --json   # -> .data.session_uuid
```

- `--token` matches exactly the systems that token registered. A 1-install
  token ends the wait at the first match; with `--installs n` it waits for
  all n, announcing each on stderr, and a timeout prints those found so far.
- `--ip` is the reliable key when the provider reports the address. A VM's
  reported host name can differ from its VM name: Windows truncates NetBIOS
  names to 15 characters, and cloud VMs report an FQDN (below).
- The first heartbeat can take up to a minute after the installer exits, so a
  new system may register before it shows online — use `--online`.
- `--name <substring>` prints every match and picks none.
- **A failed install ends the wait early.** Each poll also reads the token's
  install reports; once failed runs plus systems found reach `--installs`, no
  more systems can arrive, so the wait exits 1 at once, listing each failure:

  ```
  install failed at packages: apt-get install exited 100 (qa-vm-1, 3m ago)
  ```

  with the install log paths. A failure on a host whose system has since
  registered (a re-run on the same VM) does not count. `--json` puts the
  failed `install_reports` (and any `systems` found) in the error details.
- A timeout exits 1 and lists the runs that never registered — failed, or
  `install started, no result yet` (the installer stopped reporting: read its
  log). `hv provision tokens --all` shows whether the token expired.

`hv systems wait --json` writes the system record (an array when several
match), so `jq -r .data.system_uuid` gives the uuid for `hv session start`.

### Install reports

Server 4.3.32.0+ installers report each run to the console: `started`,
`failed` with the step it stopped at (`download`, `packages`, `payload`,
`service`, `register`) and the installer's reason, or `registered` once its
system registers. Reports are kept 30 days.

```sh
hv provision installs --token <token-uuid>     # this token's runs
hv provision installs --key "QA acceptance"    # every run with the key or its tokens
```

```
WHEN    HOST     STATUS      STEP      REASON                       TOKEN       SYSTEM
3m ago  qa-vm-2  failed      packages  apt-get install exited 100   7c1e2f30-…  -
2h ago  qa-vm-1  registered  -         -                            7c1e2f30-…  aaaaaaaa-…
```

`--limit` takes 1–200 (default 50); `--json` is the console's
`install_reports` list. `--key` resolves like `install-command` (exit 5 no such
key, 1 when several share the name, 3 when automation is not allowed); a token
another API key minted lists nothing, like an unknown one.

The full story is in the install log on the VM:

- Linux: `/var/log/hyperview-install.log`
- Windows: `C:\ProgramData\ReadyTech\HyperView\install.log`

`failed at register` with a spent or expired token means the token ran out
before the VM finished installing: mint a fresh one with more `--ttl` or
`--installs`.

### Headless cloud VMs

- **Package index.** Stock images ship with an empty or stale apt index, and
  the installer apt-installs xterm, Xvfb, PulseAudio and GTK libraries.
  `--format cloud-init` output already sets `package_update: true`; over SSH,
  run `sudo apt-get update` before the install command.
- **No desktop session (headless Linux).** A freshly installed headless Linux
  system has no interactive session, so `hv screenshot` and `hv exec` are refused until
  `hv desktop login` starts a virtual X session. That needs a Linux user with
  a password. With cloud-init, create it at first boot:

  ```sh
  hv provision install-command --os linux --format cloud-init --ephemeral 2h \
      --os-user qa --os-password-stdin < pw.txt > user-data.yaml
  ```

  This adds a `users:` entry (`lock_passwd: false`, `/bin/bash`, the image's
  default user kept) and a `chpasswd` block. Once the system is online:

  ```sh
  hv session start <system-uuid> --task "QA run on the new VM"   # prints the session uuid
  hv desktop login --session <uuid> --username qa --password-stdin < pw.txt
  ```

  Screenshots and exec work after that. **The password lands in the VM's
  user-data in plain text**, like the install URL: use a throwaway password
  and treat the user-data as a secret.
- **FQDN host names.** GCE and most clouds report the FQDN
  (`qa-vm-1.us-central1-a.c.<project>.internal`), so `--host qa-vm-1` does not
  match. `--host` takes the whole FQDN; `--token` or `--ip` is simpler.
  `hv systems get` shows it as `FQDN:`.
- **Window manager and accessibility (server 4.3.32.0+).** The headless
  session now runs a window manager and an accessibility bus, so `hv ui tree`
  and `hv ui find` work there, dialogs open centred over their window, focus
  behaves like a desktop, and the screen is the key's display resolution
  (default 1920x1080). On older servers there is no window manager (dialogs at
  0,0, `hv wait` reports `no_window_manager`) and no accessibility tree.
- **Qt apps that ignore input.** If a Qt app (KeePassXC, for one) ignores
  every click and key while an xterm in the same session receives them,
  relaunch it with `QT_XCB_NO_XI2=1` in its environment. The server team is
  investigating; until they report, this is the workaround.
- **exec is not elevated** (SKILL.md, "Admin work and elevation"): on a provisioned VM the
  cloud-init `--os-user` has no sudo, so preinstall what you need in
  cloud-init. On Windows, install after boot through the UAC prompt as
  SKILL.md describes (`msiexec /qn` returns 1625).
- **Closing what spawn started (Windows).** A process `hv spawn` started
  carries a different token from `hv exec` (still the user's, not elevated),
  so `taskkill` through exec fails with Access denied. Close its window instead: `hv window close --session <uuid> <id>`.

## 5. Teardown

1. End your own session on the system: `hv session end <session-uuid>`.
2. Destroy the VM with your IaC tool.
3. Retire its system record:

```sh
hv systems retire --token <token-uuid> --wait   # every system the token registered
hv systems retire <system-uuid-or-name> --wait  # one system
```

Or skip step 3 with `--ephemeral` at mint time.

- An API key retires **only systems its own tokens registered** — never any
  other system (exit 3 `ERR_SYSTEM_NOT_RETIRABLE_BY_KEY`).
- Output is one line per system: `retired <host> (<uuid8>): deleted` (no
  session history) or `: pending delete` (purged after billing and the
  account's grace window). Refusals go to stderr as `refused <host>: <reason>`;
  any refusal exits 1. `--json` carries `{retired, refused}`.
- A system that is still **online** is refused — destroy the VM first.
  `--wait` retries every `--interval` (10s) until `--timeout` (5m), since a
  destroyed VM takes a heartbeat window to read offline.
- A system with **open sessions** is refused and `--wait` never retries it:
  end them with `hv session end` (the uuids are listed) and retire again.
- `--token` also revokes the token if it can still install.

Tell the user which systems you created and how you retired them.

See also `hv guide provision`, `hv provision install-command --help` and
`hv systems retire --help`.
