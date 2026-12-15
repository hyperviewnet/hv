## hv desktop unlock

Unlock the locked session of the currently logged-in remote user

### Synopsis

Validate the password and clear the lock on the remote session of the user
who is already logged in. Never switches users and never starts a new
session, so there is no --username. Succeeds with no_change=true when the
session isn't locked; fails when no user is logged in at all (use
'hv desktop login' for that).

```
hv desktop unlock [flags]
```

### Options

```
      --approval-reason string   with --request-approval: why you need to run this, shown verbatim to whoever decides (max 500 chars)
  -h, --help                     help for unlock
      --intent string            free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --password string          password (INSECURE: prefer --password-stdin)
      --password-stdin           read the password from stdin
      --request-approval         if the call is blocked by the approval gate, ask for approval of this exact call — the account's guardian or a person decides (exits 9; re-run the same command once approved)
      --say string               Show this message on the remote screen while performing the action (needs ui.notify; ≤200 chars)
      --say-position string      with --say: screen anchor — top-left|top-center|top-right|bottom-left|bottom-center|bottom-right (default: keep the current one)
      --say-sticky               with --say: leave the message up until something replaces it or 'hv say --session <uuid> --clear' takes it down
      --session string           session UUID to target (required; printed by 'hv session start')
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

* [hv desktop](hv_desktop.md)	 - Log in/out and lock the interactive session on a remote system

