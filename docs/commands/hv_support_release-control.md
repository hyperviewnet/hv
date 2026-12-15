## hv support release-control

Hand control back to the person (session returns to view-only)

### Synopsis

Return the session to view-only. No prompt appears on the person's side,
and any open control-request prompt is withdrawn. Safe to run when the
session is already view-only.

--say "&lt;text&gt;" puts a closing line on their screen as control goes back
(needs ui.notify — 'hv guide narration').

Needs the DesktopAgent from server 4.0.8.0+; older agents exit 78.

Server-side: POST /api/automation/session/{uuid}/connect-mode-release.

```
hv support release-control [flags]
```

### Options

```
  -h, --help                  help for release-control
      --intent string         free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --say string            Show this message on the remote screen while performing the action (needs ui.notify; ≤200 chars)
      --say-position string   with --say: screen anchor — top-left|top-center|top-right|bottom-left|bottom-center|bottom-right (default: keep the current one)
      --say-sticky            with --say: leave the message up until something replaces it or 'hv say --session <uuid> --clear' takes it down
      --session string        session UUID to target (required; printed by 'hv session start')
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

