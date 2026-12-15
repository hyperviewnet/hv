## hv support revoke

Revoke an unused support link

### Synopsis

Revoke a PENDING or CLAIMED support link so it can no longer be used.

A link that already reached REGISTERED/SHARING is managed through the
session (the person can end it on their side at any time).

```
hv support revoke <link-uuid>
```

Server-side: POST /api/automation/support-link/{uuid}/revoke.

```
hv support revoke <link-uuid> [flags]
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

* [hv support](hv_support.md)	 - DesktopAgent support links — temporary, consent-based access to a person's desktop

