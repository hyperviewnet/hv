## hv input release-all

Release every key and button held on the system

### Synopsis

Release every key and mouse button held on the system, and print what
was released. Never presses anything; a second call releases nothing.

Run it when the run ends, before you stop, or whenever you do not know
what is held. Held state is per machine, so this also releases what another
session on the same system holds. It needs no capability — only a live
session — and works in a view-only DesktopAgent session.

```
hv input release-all --session <uuid>
```

Needs server 4.3.26.0+.

```
hv input release-all [flags]
```

### Options

```
  -h, --help             help for release-all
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

* [hv input](hv_input.md)	 - Send mouse and keyboard input to a remote system

