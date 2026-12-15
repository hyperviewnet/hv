## hv approvals

Request and track approval for gated capabilities

### Synopsis

Ask for approval of capabilities this API key cannot use yet.

Capabilities the policy sets to Guardian or Human approval need a yes
first: from the account's guardian or from a person — the output of each
request says which. 'hv capabilities check' lists them under "Requires
approval"; a tool call that hits the gate exits 9.

An approval for one exact call covers that call; an approval for a
capability covers every call of it until the grant expires.

Approvals are scoped to (API key, system), not to a session: a grant
survives the session that triggered it, so a session that idles out while
you wait costs nothing — reopen it and retry.

Prefer asking for the exact call. Re-run the blocked command with
--request-approval and the approver reads your real command line instead
of a capability code:

```
hv exec --session <uuid> --request-approval \
    --approval-reason "Building the release for OPS-4821" -- ./build.sh
hv approvals wait <approval-uuid>          # blocks until decided
hv exec --session <uuid> -- ./build.sh     # re-run; works while granted
```

A capability-wide (blanket) request is the fallback when you need a whole
capability rather than one call:

```
hv approvals request --system buildbox shell.exec file.write \
    --reason "Installing the toolchain for OPS-4821"
```

One request may be open per system at a time. A denial is final —
report it and stop; do not re-request the same capability.

```
hv approvals [flags]
```

### Options

```
  -h, --help   help for approvals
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
* [hv approvals list](hv_approvals_list.md)	 - Show this API key's open requests and live grants on the session's system
* [hv approvals request](hv_approvals_request.md)	 - Ask for approval of capabilities this API key cannot use yet on a system
* [hv approvals status](hv_approvals_status.md)	 - Show one approval request (status is data — always exits 0)
* [hv approvals wait](hv_approvals_wait.md)	 - Block until the request is decided, then exit on the verdict

