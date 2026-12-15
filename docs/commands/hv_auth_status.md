## hv auth status

Verify credentials and report their source

### Synopsis

Resolves credentials via the standard chain (flag &gt; env &gt; config) and
validates them by forcing a fresh exchange against POST /api/auth/api.
Exits 0 if valid, 2 if no credentials were resolvable, 3 if the backend
rejected them (401/403). A 5xx or transport failure means the backend was
unavailable rather than the key rejected — that reports "unavailable" and
exits 6 (backend error) or 7 (network), not 3.

```
hv auth status [flags]
```

### Options

```
  -h, --help   help for status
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

* [hv auth](hv_auth.md)	 - Manage HyperView credentials

