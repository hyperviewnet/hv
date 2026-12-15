## hv window

List and control windows on a remote system

### Synopsis

List and control windows.

```
hv window list --session <uuid> [--include-hidden] [--pid <pid>] [--json]
hv window get --session <uuid> <window> [--json]
hv window focus --session <uuid> <window>
hv window move --session <uuid> <window> --display <id> --x 100 --y 80  # id from 'hv system-info'
hv window resize --session <uuid> <window> --width 1024 --height 768
hv window minimize|maximize|restore|close --session <uuid> <window>
```

&lt;window&gt; is a window id, or a title (resolved with window list): an exact
title wins, then a case-insensitive match, prefix, or substring. Several
matches exit 1 listing "id  title"; none exit 5.

--say "&lt;text&gt;" on a control verb puts that line on the remote screen while
the window moves (needs ui.notify — 'hv guide narration').

--wait &lt;predicate&gt; / --observe &lt;target&gt; on a control verb run after it, in
the same request, scoped to that window — so no --wait-display is needed even
with nothing focused. Use them when you would otherwise screenshot next
('hv guide wait'):

```
hv window close --session <uuid> <window> --wait gone:window:"Untitled" --observe windows
(a 4.3.38.0+ server answers closed itself, and foreground when the window
stayed open; the gone wait is for older servers)
hv window move --session <uuid> <window> --display <id> --x 0 --y 0 --observe window
hv window resize --session <uuid> <window> --width 1024 --height 768 --observe window --observe-width 512
(on resize --width/--height size the window, so the image size flags are
--observe-width/--observe-height)
```

Capabilities required: window.read (list/get), window.control (everything else).

```
hv window [flags]
```

### Options

```
  -h, --help   help for window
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
* [hv window close](hv_window_close.md)	 - Close a window (sends WM_CLOSE; the answer reports closed, and foreground when the window stayed open — a save prompt; 4.3.38.0+)
* [hv window focus](hv_window_focus.md)	 - Focus a window
* [hv window get](hv_window_get.md)	 - Show one window by ID
* [hv window list](hv_window_list.md)	 - List open windows
* [hv window maximize](hv_window_maximize.md)	 - Maximize a window
* [hv window minimize](hv_window_minimize.md)	 - Minimize a window
* [hv window move](hv_window_move.md)	 - Move a window to a display-local position
* [hv window resize](hv_window_resize.md)	 - Resize a window
* [hv window restore](hv_window_restore.md)	 - Restore a window to normal size

