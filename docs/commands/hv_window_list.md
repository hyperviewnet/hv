## hv window list

List open windows

### Synopsis

List open windows. A system or application modal dialog (a macOS permission
prompt, a Gatekeeper warning, an alert panel) is marked in a DIALOG column,
and carries dialog: true in --json (server 4.3.28.0+; older servers send no
flag, so no column). A dialog blocks what is behind it — answer it before
carrying on.

```
hv window list [flags]
```

### Options

```
  -h, --help             help for list
      --include-hidden   include hidden / minimized windows
      --intent string    free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --limit int        max windows (0 = server default)
      --pid int          only windows owned by this PID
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

* [hv window](hv_window.md)	 - List and control windows on a remote system

