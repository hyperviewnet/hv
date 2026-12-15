## hv auth

Manage HyperView credentials

### Synopsis

Manage HyperView credentials — log in, check status, log out.

Credentials are an (account_uuid, api_key) pair exchanged for a short-lived
JWT via POST /api/auth/api. Resolution order:

```
1. --account-uuid / --api-key flags
2. HV_ACCOUNT_UUID + HV_API_KEY env vars
3. ~/.config/hv/config.yaml
```

Each piece falls through independently — you can put api_key in an env var
and account_uuid in the config file.

There is no separate "login state": if env vars are set, every command works
without ever running 'hv auth login'. The login command exists to write the
config file and cache a JWT for interactive use.

```
hv auth [flags]
```

### Options

```
  -h, --help   help for auth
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
* [hv auth login](hv_auth_login.md)	 - Validate credentials and cache a JWT
* [hv auth logout](hv_auth_logout.md)	 - Remove cached credentials
* [hv auth status](hv_auth_status.md)	 - Verify credentials and report their source

