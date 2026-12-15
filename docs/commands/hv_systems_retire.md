## hv systems retire

Remove systems this API key provisioned, once their VMs are gone

### Synopsis

Retire systems a provisioning token minted by this API key registered —
never any other system, whatever the key's access rules say. Retiring is
the console's delete: a system with no session history is deleted now; one
with history is scheduled for deletion (pending delete) and purged after
billing and the account's grace window.

```
hv systems retire qa-vm-1                  # one system (uuid or name)
hv systems retire --token <uuid> --wait    # every system of one token
```

Pass exactly one of a system or --token. A name resolves as in 'hv systems
get' (substring; several matches exit 1 listing them). --token also
revokes the token if it can still install.

The console refuses a system that is still online (destroy the VM first)
or has open sessions (end them first, your own included: 'hv session end').
Neither is ever forced. --wait retries an online refusal every --interval
until --timeout — a destroyed VM takes a heartbeat window to read offline;
it never retries open sessions.

Output: one line per system on stdout,

```
retired <host> (<uuid8>): deleted | pending delete
```

and each refusal on stderr as 'refused &lt;host&gt;: &lt;reason&gt;'. --json writes
{retired: [...], refused: [...]} either way.

Exit codes:

```
0  every system was retired (a token with no systems included)
1  bad flags, an ambiguous name, or any system refused
3  the system was not provisioned by this API key
5  no such system, or no such token for this API key
```

```
hv systems retire (<system-uuid-or-name> | --token <uuid>) [--wait] [--timeout 5m] [--interval 10s] [flags]
```

### Options

```
  -h, --help                help for retire
      --interval duration   with --wait: retry interval (minimum 2s) (default 10s)
      --timeout duration    with --wait: give up after this long (default 5m0s)
      --token string        retire every system this provisioning token registered
      --wait                retry while a system is still online, until --timeout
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

