# Provisioning new systems

Printed by `hv guide provision`.

hv drives systems that already run the HyperView server. It does not
create VMs — use your infrastructure tool for that (OpenTofu/Terraform,
gcloud, aws, az, ...) and hand it the HyperView server install command
from hv.

Pick the installation key first. A key decides who owns the new systems
and which folder they land in:

```
hv provision keys [--all]               # in scope; --all adds the rest
```

With one in-scope key, hv uses it; with several you must pass --key.
IN SCOPE = systems installed with that key will be reachable by this API
key. --key takes an out-of-scope key too, with a warning: use a key you
own or ask an admin to add a folders rule to your key, or you will
install a system you cannot see. Not-allowed keys are not listed.

Each install-command mints a provisioning token: an install URL that works
for --ttl (default 1h) and for --installs systems (default 1), then stops.
One token per run. An IaC template that outlives one run needs a token
sized for it (--ttl up to 720h, --installs up to 500) or a fresh one per
apply. For a throwaway VM add --ephemeral &lt;duration&gt;: the console retires
the system once it has been offline that long.

Install at first boot whenever the provider supports startup data
(cloud-init / user_data / custom_data / metadata startup-script):

```
hv provision install-command --os linux --ephemeral 2h --format cloud-init
hv provision install-command --os linux                       # curl ... | sudo bash
hv provision install-command --os windows --installs 3        # PowerShell one-liner
hv provision install-command --os macos
```

stdout is only the requested text, so $(...) captures it; one stderr line
names the token. cloud-init is Linux-only. Windows startup data differs per
provider (AWS wraps PowerShell in &lt;powershell&gt;...&lt;/powershell&gt;; Azure uses
a custom script extension); for macOS run the bash one-liner as root from
the provider's first-boot script.

The URL is a credential until the token is spent or expired. Keep it in the
VM's startup data, not in chat transcripts, tickets or logs.
'hv provision tokens' lists your tokens and the systems each registered;
'hv provision revoke &lt;uuid&gt;' stops an unspent one.

Fallback when startup data is unavailable: provision the VM, reach it
over SSH (Linux/macOS) or WinRM/PowerShell remoting (Windows), run the
same command there, then continue through hv only.

Wait for registration, then drive it:

```
hv systems wait --token <uuid> --online --timeout 10m
hv systems wait --ip <vm-ip> --online      # without the token uuid
hv session start <system-uuid> --task "<what the session is for>"
```

--token waits for every install the token allows, and stops early (exit
1) once failed runs plus systems found account for them all, printing
each failure as "install failed at &lt;step&gt;: &lt;reason&gt; (&lt;host&gt;, &lt;when&gt;)".
The first heartbeat can take up to a minute after the installer exits.
--host is the exact host name or FQDN; it may not match the VM name
(Windows truncates host names to 15 characters).

Every installer run reports (server 4.3.32.0+): LAST INSTALL in 'hv
provision keys' and 'tokens' shows the newest, and

```
hv provision installs --token <uuid>       # or --key <name|uuid>
```

lists each run: started, failed at a step with the installer's reason, or
registered. A failure or timeout means reading the install log on the VM:
/var/log/hyperview-install.log or
C:\ProgramData\ReadyTech\HyperView\install.log.

Headless cloud VMs:
- Stock images need a package index refresh: the installer apt-installs

```
X and audio packages. --format cloud-init sets package_update: true;
over SSH run 'sudo apt-get update' before the install command.
```

- A fresh headless Linux system has no desktop session, so screenshot

```
and exec are refused until 'hv desktop login --username U --password-stdin' (in a
session) starts a virtual X session. On a cloud-init install-command,
--os-user U --os-password-stdin creates that user; the
password lands in the VM's user-data, like the token.
```

- GCE and most clouds report an FQDN such as

```
qa-vm-1.us-central1-a.c.<project>.internal: --host qa-vm-1 does not
match it. Wait by --token or --ip, or pass --host the whole FQDN.
```

- The key's video driver mode must be unset or VIRTUAL on a cloud VM:

```
HARDWARE installs no virtual display, so 'hv desktop login' cannot
create a session.
```

- From server 4.3.32.0 the headless session has a window manager and an

```
accessibility bus: 'hv ui tree/find' work, dialogs open centred, and
the screen is the key's display resolution (default 1920x1080). A Qt
app that ignores clicks and keys: relaunch it with QT_XCB_NO_XI2=1.
```

- exec is not elevated (no sudo on Linux; a filtered token on Windows,

```
so 'msiexec /qn' returns 1625). On Windows, launch the installer
elevated and click the UAC prompt through hv: while it is up the
screenshot's session_state reads locked — do not unlock, click Yes
('hv guide admin'). An app hv spawn started may refuse exec's kill
(Access denied): 'hv window close' it instead.
```

Teardown: end your own session ('hv session end'), destroy the VM with
your IaC tool, then

```
hv systems retire --token <uuid> --wait    # or one: hv systems retire <system>
```

or rely on --ephemeral. An API key retires only systems its own tokens
registered. A system with session history goes to pending delete; one
without is deleted. Online systems are refused (--wait retries until the
VM reads offline); open sessions are refused until ended.
