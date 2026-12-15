## hv approvals list

Show this API key's open requests and live grants on the session's system

### Synopsis

List the approval state for this API key on the system behind a
session: requests still waiting for a decision, and grants currently in force
with the time left on each.

Grants belong to (API key, system), not to the session — one made during
an earlier session on the same system still shows up here.

Each row says how wide it is: [exact call] covers only the one call it was
bound to, [capability-wide] covers every call of its capabilities. Read
the bound call itself with 'hv approvals status &lt;approval-uuid&gt;'.

An empty list on both sides means nothing is gated right now or nothing
has been asked for — 'hv capabilities check' says which it is.

Server-side: GET /api/automation/session/{uuid} (the approvals block).

```
hv approvals list --session <uuid> [flags]
```

### Options

```
  -h, --help             help for list
      --session string   session UUID to target (required; printed by 'hv session start')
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

* [hv approvals](hv_approvals.md)	 - Request and track approval for gated capabilities

