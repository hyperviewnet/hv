## hv systems

List and look up systems in your HyperView account

### Synopsis

List and look up systems within the API key's allowed scope.

```
hv systems list [--folder <uuid>] [--online-only] [--json]
hv systems get  <uuid-or-name> [--json]
hv systems wait (--host <exact> | --ip <exact> | --name <substring> |
                 --token <uuid>) [--online] [--timeout 10m] [--interval 10s]
hv systems retire (<uuid-or-name> | --token <uuid>) [--wait] [--timeout 5m]
```

Server-side: GET /api/automation/systems and GET /api/automation/system/{uuid}.
Name resolution is case-insensitive substring against host_name, fqdn,
alias, and ip_address — same semantics as the backend's name_filter query.
'wait' polls the list until a newly installed system registers; 'retire'
removes systems this API key provisioned once their VMs are gone.

```
hv systems [flags]
```

### Options

```
  -h, --help   help for systems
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

* [hv](hv.md)	 - HyperView command-line interface
* [hv systems get](hv_systems_get.md)	 - Look up a system by UUID or name
* [hv systems list](hv_systems_list.md)	 - List systems within the API key's allowed scope
* [hv systems retire](hv_systems_retire.md)	 - Remove systems this API key provisioned, once their VMs are gone
* [hv systems wait](hv_systems_wait.md)	 - Wait for a newly installed system to register

