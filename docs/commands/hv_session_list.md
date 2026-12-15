## hv session list

List this API key's open automation sessions

### Synopsis

List the caller's currently-active automation sessions.

```
hv session list [--json]
```

Server-side: GET /api/automation/sessions.

```
hv session list [flags]
```

### Options

```
  -h, --help        help for list
      --limit int   max rows per page (0 = server default)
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

* [hv session](hv_session.md)	 - Manage automation sessions

