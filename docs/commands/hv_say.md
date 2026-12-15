## hv say

Show a message on the remote screen (or clear it)

### Synopsis

Put one line in the remote system's narration bar, so the person
watching knows what you are doing and why.

```
hv say --session <uuid> "Reviewing your network configuration…"
hv say --session <uuid> "Installing the printer driver — this takes a minute" --sticky
hv say --session <uuid> "Checking the logs" --position top-center --duration 15000
hv say --session <uuid> --clear
```

The bar holds ONE message: a new one replaces the previous one, and there
is no history. Use 'hv say' for a phase of work ("now checking the logs"),
and --say on an action command for the action itself ("clicking Save") —
that way the line and the thing it describes cannot drift apart.

Without --sticky or --duration the message fades on the server default
(8s). --sticky leaves it up until something replaces it or
'hv say --session &lt;uuid&gt; --clear' takes it down — pair a sticky message
with a clear, or the person is left reading a stale line.

Text is plain and capped at 200 characters. The bar is left out of
screenshots by default ('hv screenshot --include-narration', server
4.3.28.0+, keeps it in), though it does show up in 'hv ui tree' as a panel named "HyperView Assistant" — ignore it.

Capabilities required: ui.notify (view-only: narrating never needs control).
Needs server 4.3.1.0+; older systems exit 78.

Server-side: POST /api/automation/session/{uuid}/message.

```
hv say <text> [flags]
```

### Options

```
      --clear             take the current message down (takes no text and no other flags)
      --duration int      how long to show it, in ms (1000-60000; mutually exclusive with --sticky)
  -h, --help              help for say
      --intent string     free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --position string   screen anchor: top-left|top-center|top-right|bottom-left|bottom-center|bottom-right (default: keep the current one)
      --session string    session UUID to target (required; printed by 'hv session start')
      --sticky            leave the message up until it is replaced or cleared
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

