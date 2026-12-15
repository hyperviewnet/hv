## hv system-info

Fetch a live system-info snapshot for a session

### Synopsis

Fetch a fresh system-info snapshot for an open session: OS, hostname,
session state, logged-in user, displays, the active window, and available
shells.

This reads the *live* state of an existing session, so re-run it whenever the
screen state may have changed (a user logged in, a display was added, the
foreground window moved). It is distinct from 'hv inspect', which probes a
*system* before you have a session (and may open an ephemeral one).

The displays list is the authoritative source of display ids: pass a
display's id to --display on 'hv screenshot', 'hv input', and
'hv window move'. The backend flags exactly one display primary and lists it
first — read the id from here rather than assuming 0.

```
hv system-info --session <uuid>
hv system-info --session <uuid> --json
```

Capabilities required: system.info.

```
hv system-info [flags]
```

### Options

```
  -h, --help             help for system-info
      --intent string    free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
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

* [hv](hv.md)	 - HyperView command-line interface

