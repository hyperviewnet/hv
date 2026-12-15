## hv input key-down

Press one key and leave it down

### Synopsis

Press one key and leave it down until key-up, release-all, or
--timeout-ms without an input call. --key is ONE name — a modifier (shift,
ctrl, alt, meta), a named key (Return, Tab, Up, F5), a letter or a digit —
never a chord or a symbol.

```
hv input key-down --session <uuid> --key shift
hv input key --session <uuid> --key Down            # repeat: extends the selection
hv input key-up --session <uuid>   --key shift
```

A modifier held here is left alone by chords and --modifiers. A held letter
auto-repeats on Linux, not on Windows. --timeout-ms is as on mouse-down
(1000-300000, default 120000). --allow-secure is as on 'hv input type'
(server 4.3.28.0+).

No --say, --wait or --observe: a release or a lone key is too small an
action to narrate or observe — take a screenshot after it if you need one.

Held state is per machine, shared by every session and person on it. The
human always wins: if someone releases what you hold, your next input is not
sent and exits 1 (ERR_AUTOMATION_INPUT_WAS_RELEASED) — take a screenshot and
repeat from the press. Run 'hv input release-all' when the run ends or the
state is unknown.

Capabilities required: input.keyboard. Needs server 4.3.26.0+.

```
hv input key-down [flags]
```

### Options

```
      --allow-secure        allow typing while a password field has focus; the server otherwise refuses it (409 ERR_AUTOMATION_SECURE_INPUT) — pass only when the person asked for that typing (server 4.3.28.0+, older systems exit 78)
  -h, --help                help for key-down
      --if-active-pid int   only act if this PID owns the foreground window (0 = no guard)
      --intent string       free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --key string          one key name: shift, ctrl, Return, Up, a, … (not a chord)
      --session string      session UUID to target (required; printed by 'hv session start')
      --timeout-ms int      release on its own after this many ms without an input call (1000-300000) (default 120000)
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

