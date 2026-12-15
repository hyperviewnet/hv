## hv provision revoke

Stop a provisioning token installing anything more

### Synopsis

Revoke a provisioning token this API key minted: its install URL stops
working at once. Systems it already registered are untouched — retire
them with 'hv systems retire --token &lt;uuid&gt;' (which revokes the token too).

Revoking a token that is already spent, expired or revoked is a no-op
success.

Exit codes:

```
0  the token can no longer install
5  no token minted by this API key has that uuid
```

```
hv provision revoke <token-uuid> [flags]
```

### Options

```
  -h, --help   help for revoke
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

* [hv provision](hv_provision.md)	 - Get the HyperView server install command for new VMs

