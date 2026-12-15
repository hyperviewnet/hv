## hv auth login

Validate credentials and cache a JWT

### Synopsis

Validate (account_uuid, api_key) against POST /api/auth/api and cache
the returned JWT in ~/.config/hv/state.yaml.

When HV_ACCOUNT_UUID + HV_API_KEY are both set, login uses those values
and asks before writing them to ~/.config/hv/config.yaml. With env vars
missing, login prompts interactively and saves the config automatically.

```
hv auth login [flags]
```

### Options

```
  -h, --help   help for login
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

