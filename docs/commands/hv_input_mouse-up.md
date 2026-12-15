## hv input mouse-up

Release a mouse button held by mouse-down

### Synopsis

Release a mouse button, optionally after the pointer travels to
--display/--x/--y. Never refused: when nothing was held it prints "nothing
was held" and sends nothing.

```
hv input mouse-up --session <uuid>
hv input mouse-up --session <uuid> --button right --display <id> --x 600 --y 200
```

No --say, --wait or --observe: a release or a lone key is too small an
action to narrate or observe — take a screenshot after it if you need one.

Held state is per machine, shared by every session and person on it. The
human always wins: if someone releases what you hold, your next input is not
sent and exits 1 (ERR_AUTOMATION_INPUT_WAS_RELEASED) — take a screenshot and
repeat from the press. Run 'hv input release-all' when the run ends or the
state is unknown.

Capabilities required: input.mouse. Needs server 4.3.26.0+.

```
hv input mouse-up [flags]
```

### Options

```
      --button string       mouse button: left | right | middle (default "left")
      --display int         with --x/--y: travel to this display's point first (list ids with 'hv system-info') (default -1)
  -h, --help                help for mouse-up
      --if-active-pid int   only act if this PID owns the foreground window (0 = no guard)
      --intent string       free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --session string      session UUID to target (required; printed by 'hv session start')
      --x int               with --display/--y: x coordinate (display-local)
      --y int               with --display/--x: y coordinate (display-local)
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

* [hv input](hv_input.md)	 - Send mouse and keyboard input to a remote system

