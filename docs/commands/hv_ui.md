## hv ui

Find and read on-screen UI elements via the accessibility tree

### Synopsis

Query the remote system's accessibility tree (Linux AT-SPI / Windows UI
Automation) instead of hunting pixels in screenshots.

```
hv ui find --session <uuid> --name Save --role button  # locate elements by name/role
hv ui tree --session <uuid> --app gnome-calculator          # read a depth-capped tree
hv ui get-text --session <uuid> --focused                   # read an element's text
hv ui at-point --session <uuid> --display D --x X --y Y  # the element under a point
```

Elements carry a normalized cross-platform role, display-local bounds the
mouse path can click (feed the center to 'hv input click', or use
'hv input click --element NAME' to do both in one step), and an opaque id
for get-text. Password-role element values are always "[redacted]".

Coverage note: GTK/LibreOffice/Win32/WinForms/WPF expose trees out of the
box; Qt needs QT_ACCESSIBILITY=1 and Electron --force-renderer-accessibility;
some apps expose nothing (the server reports that clearly rather than
returning an empty tree).

Capabilities required: ui.read.

```
hv ui [flags]
```

### Options

```
  -h, --help   help for ui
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
* [hv ui at-point](hv_ui_at-point.md)	 - Show the UI element under a screen point
* [hv ui find](hv_ui_find.md)	 - Find UI elements by name and/or role
* [hv ui get-text](hv_ui_get-text.md)	 - Read an element's text without a screenshot
* [hv ui tree](hv_ui_tree.md)	 - Read a depth-capped accessibility tree

