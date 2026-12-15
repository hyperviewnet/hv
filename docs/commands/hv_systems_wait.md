## hv systems wait

Wait for a newly installed system to register

### Synopsis

Poll until a system matching the filter appears in the API key's scope —
typically a VM that is installing the HyperView server ('hv provision
install-command') — then print it the way 'hv systems get' does.

```
--ip    exact IPv4 match — the most reliable key when your provider
        reports the VM's address
--host  exact host name or FQDN (case-insensitive) — the whole name.
        Cloud VMs (GCE and most providers) may report
        qa-vm-1.us-central1-a.c.<project>.internal, which --host qa-vm-1
        does not match: pass the whole name, or wait by --token or --ip.
        Windows truncates NetBIOS names to 15 characters.
--name  case-insensitive substring across host name / FQDN / alias /
        IP. Every match is printed and none is picked for you.
--token a provisioning token uuid from 'hv provision install-command':
        only systems that registered with it. With a 1-install token
        the first match ends the wait; with --installs n it waits until
        n systems are in (each is announced on stderr as it arrives).
        Each poll also reads the token's install reports (server
        4.3.32.0+): once failed runs plus systems found reach the
        token's installs, the wait stops early with each failure's step
        and reason.
```

Pass exactly one. --online also waits for the system to come online; a
newly registered system can take one heartbeat interval (up to a minute)
to show online.

Several matches (duplicate registrations, or a broad --name) are all
printed; --json then writes an array instead of one object.

A timeout or failure names the install logs to read on the VM:
/var/log/hyperview-install.log (Linux),
C:\ProgramData\ReadyTech\HyperView\install.log (Windows).

Exit codes:

```
0  at least one system matched (--token: as many as the token installs)
1  bad flags, the local --timeout elapsed, or --token installs failed
   (prints the systems found so far; --json puts them and the
   install_reports in the error details)
5  --token names no token this API key minted
```

```
hv systems wait (--host <exact> | --ip <exact> | --name <substring> | --token <uuid>) [--online] [--timeout 10m] [--interval 10s] [flags]
```

### Options

```
  -h, --help                help for wait
      --host string         exact host name or FQDN (case-insensitive)
      --interval duration   poll interval (minimum 2s) (default 10s)
      --ip string           exact IPv4 address
      --name string         case-insensitive substring across host name / FQDN / alias / IP
      --online              also wait for the system to be online
      --timeout duration    give up after this long (default 10m0s)
      --token string        provisioning token uuid: systems that registered with it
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

* [hv systems](hv_systems.md)	 - List and look up systems in your HyperView account

