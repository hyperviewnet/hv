## hv systems get

Look up a system by UUID or name

### Synopsis

Look up a system by UUID or by name. Names are matched case-insensitively
as a substring against host name, FQDN, alias, and IP address.

Exit codes:

```
0  exactly one match
1  multiple matches — disambiguation list printed
5  no match
```

```
hv systems get <uuid-or-name> [flags]
```

### Options

```
  -h, --help   help for get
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

