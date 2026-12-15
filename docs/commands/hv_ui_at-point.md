## hv ui at-point

Show the UI element under a screen point

### Synopsis

Hit-test a display-local point: the window under it by z-order, then the
element inside that window, the one a click there would land on.

```
hv ui at-point --session <uuid> --display 24969216 --x 140 --y 83
```

This is the check 'hv input click --element' runs at the element's centre
before clicking: when the tree reports bounds off from where an app draws,
the element here is not the one find returned. Prints the element, its
window and application, and its nearest ancestry (path). A point over
nothing accessible prints "no element at" and exits 0.

--display takes an OS display id (list ids with 'hv system-info').

```
hv ui at-point [flags]
```

### Options

```
      --display int      display ID the point is on (list ids with 'hv system-info') (default -1)
  -h, --help             help for at-point
      --intent string    free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --session string   session UUID to target (required; printed by 'hv session start')
      --x int            x coordinate (display-local)
      --y int            y coordinate (display-local)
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

