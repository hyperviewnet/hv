## hv support status

Show a support link's current status

### Synopsis

Show one support link.

Statuses: PENDING (waiting for the person) → CLAIMED (they ran the
installer) → REGISTERED (agent connected) → SHARING (they picked what to
share — open a session now) → ENDED. REVOKED and EXPIRED are terminal.
Only while SHARING: connect_url, a secret browser link to their session.

```
hv support status <link-uuid> [--json]
```

Server-side: GET /api/automation/support-link/{uuid}.

```
hv support status <link-uuid> [flags]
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

* [hv support](hv_support.md)	 - DesktopAgent support links — temporary, consent-based access to a person's desktop

