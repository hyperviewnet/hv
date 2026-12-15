## hv capabilities check

Report capabilities actually granted on a session

### Synopsis

Report capabilities granted on the resolved session.

Groups capabilities into three states:

```
- granted              : usable right now, no further steps
- approval_required    : granted by policy, but needs approval first from
                         the account's guardian or a person (policy mode
                         Guardian or Human approval). An exact-call
                         approval covers one call, a capability approval
                         every call until it expires. Ask with
                         'hv approvals request'; a tool call that hits the
                         gate exits 9
- denied               : keys defined by the registry but not granted at all
- risky_granted        : intersection of granted ∩ risky — usable-now
                         risky keys, so gated ones are NOT listed here
```

approval_required is empty when no granted capability is set to Approval
required or Guardian.

Exit codes: 0 valid, 4 no session resolvable, 3 capability/auth denied.

```
hv capabilities check [flags]
```

### Options

```
  -h, --help             help for check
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

* [hv capabilities](hv_capabilities.md)	 - Inspect the automation capability catalog

