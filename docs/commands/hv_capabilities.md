## hv capabilities

Inspect the automation capability catalog

### Synopsis

Inspect the capability surface.

```
hv capabilities list    — the canonical catalog (bundled into this binary)
hv capabilities check --session <uuid>   — what's actually granted on a session
```

The list output is the static catalog from the backend's CAPABILITY_REGISTRY
(refreshed at CLI build time). 'check' calls the backend's per-session
endpoint and groups capabilities into granted / requires approval / denied:
a report of what the key may do, for answering the person or reading a
refusal. The console decides when a call is made.

```
hv capabilities [flags]
```

### Options

```
  -h, --help   help for capabilities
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
* [hv capabilities check](hv_capabilities_check.md)	 - Report capabilities actually granted on a session
* [hv capabilities list](hv_capabilities_list.md)	 - Print the bundled capability registry

