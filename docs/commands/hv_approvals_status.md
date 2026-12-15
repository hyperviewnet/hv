## hv approvals status

Show one approval request (status is data — always exits 0)

### Synopsis

Print the current state of an approval request: status, the capabilities
it covers, the system, what it actually grants, the reason given, the
decision and any note, and how long is left on the current deadline (the
request window while PENDING, the grant window while APPROVED).

The scope line is the important one. A bound row shows the exact call it
covers — the command line, the file operation and path, the clipboard
preview — as the backend canonicalized it, plus "Single use: yes" when the
approver narrowed it to one shot. A blanket row instead reads "every
&lt;codes&gt; call on this system until the grant expires".

This is the non-blocking read — it exits 0 whatever the status, so poll
it when you don't want 'hv approvals wait' to block or to decide your
exit code for you. Requests belonging to another API key read as not
found (exit 5).

Server-side: GET /api/automation/approval/{uuid}.

```
hv approvals status <approval-uuid> [flags]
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

* [hv approvals](hv_approvals.md)	 - Request and track approval for gated capabilities

