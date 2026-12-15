## hv approvals wait

Block until the request is decided, then exit on the verdict

### Synopsis

Poll an approval request until the account's guardian or a person
decides it. While it waits, it says which one is reviewing, and prints one
line if the guardian passes the request to a person.

Prints the final status and exits on the verdict, so scripts can branch
without parsing:

```
0  APPROVED — the grant is live; retry the tool call now
3  DENIED or REVOKED — the guardian or a person said no. Report it and
   stop; do not re-request the same capability
1  EXPIRED (nobody decided in time) or the local --timeout elapsed
```

On APPROVED, read the summary line: the approver chooses how wide the
grant is. "this exact call" covers only the command you asked about,
"one use of this exact call" is spent the moment it runs, and "all &lt;codes&gt;
calls" is the capability-wide grant.

A local timeout does not cancel the request — it may still be decided
later; re-check with 'hv approvals status &lt;uuid&gt;'.

The poll interval is 5s. Server-side: GET /api/automation/approval/{uuid}.

```
hv approvals wait <approval-uuid> [--timeout 15m] [flags]
```

### Options

```
  -h, --help               help for wait
      --timeout duration   give up waiting after this long (the request stays open) (default 15m0s)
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

