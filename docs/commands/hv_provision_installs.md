## hv provision installs

List what HyperView server installers reported, per run

### Synopsis

List the installer runs reported for one installation key (runs that
presented the key or any token minted for it) or one provisioning token
this API key minted, newest first. Server 4.3.32.0+ installers report.

```
WHEN    when the run first reported
HOST    the host name the installer saw
STATUS  started, failed (gave up) or registered (its system registered)
STEP    where a failed run stopped: download, packages, payload,
        service or register
REASON  the installer's own words
TOKEN   the token the run presented ('-' = the key itself)
SYSTEM  the system it registered
```

A run that stays "started" never finished: read the install log on the VM,
/var/log/hyperview-install.log (Linux) or
C:\ProgramData\ReadyTech\HyperView\install.log (Windows). Reports are
kept 30 days. A token another API key minted lists nothing, like an
unknown one.

Exit codes:

```
0  listed (an empty list included)
1  bad flags, or several keys share that name (they are listed)
3  the key exists but an admin has not allowed automation to use it
5  --key names no key available to this API key
```

```
hv provision installs (--key <name|uuid> | --token <uuid>) [--limit 50] [flags]
```

### Options

```
  -h, --help           help for installs
      --key string     installation key uuid or exact name
      --limit int      newest runs to list (1–200) (default 50)
      --token string   provisioning token uuid this API key minted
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

