## hv provision install-command

Mint a provisioning token and print its install command for one OS

### Synopsis

Mint a provisioning token for an installation key and print the HyperView
server install command around it for one OS, and nothing else on stdout,
so it can be captured:

```
CMD=$(hv provision install-command --os linux --ephemeral 2h)
```

Every invocation mints a NEW token. The token installs for --ttl (default
1h, 5m–720h) and for at most --installs systems (default 1, 1–500), then
stops; installs are counted when a system registers. An IaC template that
outlives one run (a launch template, an autoscaling group) needs a token
sized for it — raise --ttl and --installs — or a fresh token per apply.

--ephemeral &lt;duration&gt; (5m–720h) makes the systems this token registers
ephemeral: the console retires each once it has been offline that long.
The default for a throwaway VM. Without it they stay until
'hv systems retire'.

Formats:

```
command     (default) the one-liner — bash for Linux/macOS (run as root),
            PowerShell for Windows (run elevated)
url         just the install-script URL
cloud-init  a #cloud-config block that runs the installer at first boot
            (Linux only; for Windows and macOS wrap --format command in
            your provider's first-boot mechanism). It sets
            package_update: true — the installer apt-installs X and
            audio packages, which fails on a stock cloud image until the
            package index is refreshed.
```

A fresh headless system has no desktop session, so it refuses exec and
screenshots until 'hv desktop login' starts one, and that login needs an
OS user with a password. With cloud-init, --os-user &lt;name&gt; creates that
OS user on the VM (password login, bash) for 'hv desktop login', with the
password read from --os-password-stdin:

```
echo "$OS_PW" | hv provision install-command --os linux \
    --format cloud-init --os-user qa --os-password-stdin
```

then, once the system is online and a session is open:

```
echo "$OS_PW" | hv desktop login --session <uuid> --username qa --password-stdin
```

The password lands in the VM's user-data in plain text, like the install
URL: treat the user-data as a secret, and use a throwaway password.

--key takes a key's uuid or exact name (case-insensitive), in scope or
not. Without it, hv uses the only in-scope key, and refuses to guess when
there are several; it never picks an out-of-scope key. When systems installed with the key would be out of this API key's reach,
a warning goes to stderr (in --json, read data.in_scope instead). One line
on stderr names the token, its limits and how to list or revoke it; --json
has it all in data.token.

The URL is a credential until the token is spent or expired. Keep it in
the VM's startup data, not in chat, tickets or logs.

Exit codes:

```
0  printed
1  bad flags, or several in-scope keys and no --key (they are listed)
3  the key exists but an admin has not allowed automation to use it
5  no such key, or no --key and no in-scope key
```

```
hv provision install-command --os linux|macos|windows [--key <name|uuid>] [--format command|url|cloud-init] [--ttl 1h] [--installs 1] [--label <text>] [--ephemeral <duration>] [--os-user <name> --os-password-stdin] [flags]
```

### Options

```
      --ephemeral duration   retire the token's systems once offline this long (5m–720h; default off)
      --format string        output: command | url | cloud-init (Linux only) (default "command")
  -h, --help                 help for install-command
      --installs int         how many systems may register with the token (1–500) (default 1)
      --key string           installation key uuid or exact name (default: the only in-scope key)
      --label string         free text to recognise the token by, e.g. the VM or pipeline
      --os string            target OS: linux | macos | windows (required)
      --os-password-stdin    read --os-user's password from stdin
      --os-user string       cloud-init only: also create this OS user on the VM for 'hv desktop login'
      --ttl duration         how long the token can install (5m–720h) (default 1h0m0s)
```

### Options inherited from parent commands

```
      --account-uuid string    HyperView account UUID (overrides HV_ACCOUNT_UUID env and config file)
      --api-key string         HyperView API key (overrides HV_API_KEY env and config file)
      --console-url string     HyperView console origin (overrides HV_CONSOLE_URL env and config file; default https://console.hyperview.net)
      --dry-run                for write commands: print the planned request and exit 0 (no network call)
      --json                   machine-readable JSON output
      --output-schema string   pin the --json output schema version (current: 1) (default "1")
      --verbose                verbose request logging (credentials always redacted)
```

### SEE ALSO

* [hv provision](hv_provision.md)	 - Get the HyperView server install command for new VMs

