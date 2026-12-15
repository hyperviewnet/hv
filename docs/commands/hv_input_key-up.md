## hv input key-up

Release a key held by key-down

### Synopsis

Release one key. Never refused: when it was not held it prints "nothing
was held" and sends nothing.

```
hv input key-up --session <uuid> --key shift
```

No --say, --wait or --observe: a release or a lone key is too small an
action to narrate or observe — take a screenshot after it if you need one.

Held state is per machine, shared by every session and person on it. The
human always wins: if someone releases what you hold, your next input is not
sent and exits 1 (ERR_AUTOMATION_INPUT_WAS_RELEASED) — take a screenshot and
repeat from the press. Run 'hv input release-all' when the run ends or the
state is unknown.

Capabilities required: input.keyboard. Needs server 4.3.26.0+.

```
hv input key-up [flags]
```

### Options

```
  -h, --help                help for key-up
      --if-active-pid int   only act if this PID owns the foreground window (0 = no guard)
      --intent string       free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --key string          the key name given to key-down
      --session string      session UUID to target (required; printed by 'hv session start')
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

