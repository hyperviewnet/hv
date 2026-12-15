## hv input drag

Drag the mouse along a polyline path

### Synopsis

Press a mouse button and drag through a path of points, then release.

Provide 2-4096 points with repeated --point flags (each "x,y", display-local):

```
hv input drag --session <uuid> --display <id> --point 100,100 --point 500,400
hv input drag --session <uuid> --display <id> --point 10,10 --point 200,200 --point 400,100 --duration-ms 1500
```

A drag may cross monitors: suffix a point with "@&lt;display&gt;" to place it on
that display (its x,y are then local to that display). Points without a
suffix belong to --display.

```
hv input drag --session <uuid> --display 65536 --point 100,100 --point 1878,400 --point 30,400@65537 --point 1680,480@65537
```

Or drag between two UI elements, found by name like 'hv input click --element':

```
hv input drag --session <uuid> --from-element Firefox --to-element Applications --window Firefox --from-role image --to-role image
```

Each end must match exactly one on-screen element (narrow with --from-role /
--to-role, --app, --window, or --exact); the drag runs from the centre of the
first to the centre of the second. A name often matches more than one thing in
an application (an icon, a window title, a volume on the desktop), so scope to
the window and give each end's role. --app/--window/--exact scope both ends;
--to-app/--to-window scope the drop end instead, for a target in another
application. Both elements are required together and replace --point and
--display. Before the drag, hv checks what is really under each centre
('hv ui at-point') and refuses, dragging nothing, when it is a different
control (exit 5); --no-hit-test skips the check. With --dry-run the planned
finds and hit-tests are printed.

--display takes an OS display id (list ids with 'hv system-info').

--duration-ms is the TOTAL stroke time across all segments (default: a ~900ms floor).

--modifiers ctrl,alt,shift,meta are held for the whole stroke (server 4.3.26.0+).

Capabilities required: input.mouse (+ ui.read with --from-element).

```
hv input drag [flags]
```

### Options

```
      --app string              with --from-element: only search this application: case-insensitive substring of the process or executable name (msedge, firefox, soffice), not the window title. On Windows only the app's first top-level window is searched; pass --window <id> for another (also the drop end unless --to-app/--to-window is set)
      --button string           mouse button: left | right | middle (default "left")
      --display int             target display ID (list ids with 'hv system-info') (default -1)
      --duration-ms int         total stroke time in ms (0 = server floor)
      --exact                   with --from-element: match the names (and app) byte for byte, at both ends
      --format string           with --observe window/screen: png | jpeg | webp (default png, or inferred from the --output extension)
      --from-element string     drag from the centre of the UI element with this accessibility name (with --to-element; instead of --display/--point)
      --from-role string        with --from-element: require this role
      --height int              with --observe window/screen: scale the image to this height, 1-4096 px
  -h, --help                    help for drag
      --if-active-pid int       only act if this PID owns the foreground window (0 = no guard)
      --intent string           free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --modifiers string        comma-separated modifiers held during the gesture: ctrl,alt,shift,meta
      --no-hit-test             with --from-element: drag between the reported centres without checking what is under them
      --no-settle               with --wait: return as soon as the predicate holds, without waiting for the screen to stop changing
      --observe string          after the action (and --wait), return: tree | text:<name>[/<role>] | windows | window | screen — prefer tree or text over window/screen
      --observe-exact           with --observe text:: match the name byte for byte instead of forgivingly
      --observe-max-depth int   with --observe tree/text:: tree walk depth, 1-25 (default 8)
      --output string           with --observe window/screen: destination file, or '-' for raw image bytes on stdout (default: a temp file whose path is printed)
      --point stringArray       a path vertex as "x,y" or "x,y@display" (repeat; 2-4096 points)
      --say string              Show this message on the remote screen while performing the action (needs ui.notify; ≤200 chars)
      --say-position string     with --say: screen anchor — top-left|top-center|top-right|bottom-left|bottom-center|bottom-right (default: keep the current one)
      --say-sticky              with --say: leave the message up until something replaces it or 'hv say --session <uuid> --clear' takes it down
      --session string          session UUID to target (required; printed by 'hv session start')
      --settle-timeout-ms int   with --wait: cap on waiting for the screen to stop changing, 0-5000 ms (default 2000)
      --to-app string           with --to-element: search this application for the drop end instead of --app/--window
      --to-element string       drop at the centre of the UI element with this accessibility name (with --from-element)
      --to-role string          with --to-element: require this role
      --to-window string        with --to-element: search this window for the drop end instead of --app/--window
      --wait string             after the action, wait until: stable | window:<name> | element:<name>[/<role>] | text:<text> | process:<name> (gone: before window/element/text waits for it to disappear). Use only when you would otherwise screenshot next — 'hv guide wait'
      --wait-app process        with --wait: only match this process (forgiving); a window wait then needs no name (server 4.3.28.0+)
      --wait-display int        with --wait/--observe: the display id the wait and observation are about — needed on a multi-display box with no focused window (not the action's own --display)
      --wait-exact              with --wait: match the name byte for byte instead of forgivingly
      --wait-max-depth int      with --wait element:/text:: tree depth one probe walks, 1-25 (server default 25 on 4.3.38.0+, 8 before; LibreOffice Calc cells need 12 on older servers)
      --wait-timeout-ms int     with --wait: how long the predicate may take to hold, 1-20000 ms (default 3000; raise it for app launches)
      --width int               with --observe window/screen: scale the image to this width, 1-4096 px (aspect ratio kept)
      --window string           with --from-element: only search this window — window id, or a title (resolved with window list) (also the drop end unless --to-app/--to-window is set)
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

