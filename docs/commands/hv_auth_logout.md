## hv auth logout

Remove cached credentials

### Synopsis

Strips api_key from ~/.config/hv/config.yaml (preserving console_url
and default_system) and deletes the state file (drops the cached JWT).

Logout cannot clear environment variables — if HV_API_KEY is still set
in your shell, you need to 'unset HV_API_KEY' yourself to fully log out
of this session.

```
hv auth logout [flags]
```

### Options

```
  -h, --help   help for logout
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

