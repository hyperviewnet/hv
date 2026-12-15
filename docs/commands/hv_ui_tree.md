## hv ui tree

Read a depth-capped accessibility tree

### Synopsis

Read the accessibility tree as a flat element list (each element's path
carries its ancestry as role:name segments).

```
hv ui tree --session <uuid> --app gnome-calculator
hv ui tree --session <uuid> --window 42 --max-depth 4
hv ui tree --session <uuid> --role button --role menu_item  # only these roles
```

The walk is depth-capped (server default 8, max 25); 'truncated' reports
any cut. Elements that aren't showing are listed under HIDDEN with the
server's reason (4.3.37.0+); --include-hidden keeps them in the main list.

```
hv ui tree [flags]
```

### Options

```
      --app string         only search this application: case-insensitive substring of the process or executable name (msedge, firefox, soffice), not the window title. On Windows only the app's first top-level window is searched; pass --window <id> for another
  -h, --help               help for tree
      --include-hidden     also return elements that are not on screen (listed under HIDDEN by default, with the reason)
      --intent string      free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --max-depth int      walk depth cap (1-25, server default 8)
      --role stringArray   only include these roles (repeatable; normalized names or platform synonyms)
      --session string     session UUID to target (required; printed by 'hv session start')
      --window string      scope to this window: window id, or a title (resolved with window list)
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

* [hv ui](hv_ui.md)	 - Find and read on-screen UI elements via the accessibility tree

