## hv input click

Send a mouse click (at coordinates, or on a named UI element)

### Synopsis

Click at a display-local coordinate, or on a UI element located through
the accessibility tree.

```
hv input click --session <uuid> --display <id> --x 400 --y 300
hv input click --session <uuid> --element Save   # find by name, click its center
hv input click --session <uuid> --element Save --role button --app soffice
hv input click --session <uuid> --element File --wait element:"Save As" --observe tree
```

--element runs 'hv ui find' under the hood, then clicks the center of the
single match. The name is matched forgivingly ("save as" finds "Save As…");
narrow with --role / --app / --window, or --exact, when it is ambiguous.
Zero matches or several matches fail without clicking; several are listed.
Before clicking, hv checks what is really under the centre
('hv ui at-point') and refuses, clicking nothing, when it is a different
control (exit 5) — some apps report bounds off from where they draw.
--no-hit-test clicks the reported centre anyway. With --dry-run the planned find and
hit-test are printed; the click that follows depends on their results.
--wait/--observe ride the click, not the find.

--modifiers ctrl,alt,shift,meta are held for the click — a shift-click
extends a selection, a ctrl-click adds to it (server 4.3.26.0+):

```
hv input click --session <uuid> --element A1 --modifiers shift
```

Capabilities required: input.mouse (+ ui.read with --element).

```
hv input click [flags]
```

### Options

```
      --app string              with --element: only search this application: case-insensitive substring of the process or executable name (msedge, firefox, soffice), not the window title. On Windows only the app's first top-level window is searched; pass --window <id> for another
      --button string           mouse button: left | right | middle (default "left")
      --clicks int              click count (1-3) (default 1)
      --display int             target display ID (list ids with 'hv system-info') (default -1)
      --element string          click the UI element with this accessibility name, matched forgivingly (instead of --display/--x/--y)
      --exact                   with --element: match the name (and --app) byte for byte
      --format string           with --observe window/screen: png | jpeg | webp (default png, or inferred from the --output extension)
      --height int              with --observe window/screen: scale the image to this height, 1-4096 px
  -h, --help                    help for click
      --if-active-pid int       only act if this PID owns the foreground window (0 = no guard)
      --intent string           free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --modifiers string        comma-separated modifiers held during the gesture: ctrl,alt,shift,meta
      --no-hit-test             with --element: click the reported centre without checking what is under it
      --no-settle               with --wait: return as soon as the predicate holds, without waiting for the screen to stop changing
      --observe string          after the action (and --wait), return: tree | text:<name>[/<role>] | windows | window | screen — prefer tree or text over window/screen
      --observe-exact           with --observe text:: match the name byte for byte instead of forgivingly
      --observe-max-depth int   with --observe tree/text:: tree walk depth, 1-25 (default 8)
      --output string           with --observe window/screen: destination file, or '-' for raw image bytes on stdout (default: a temp file whose path is printed)
      --role string             with --element: require this role (button, menu_item, or a platform synonym like push_button)
      --say string              Show this message on the remote screen while performing the action (needs ui.notify; ≤200 chars)
      --say-position string     with --say: screen anchor — top-left|top-center|top-right|bottom-left|bottom-center|bottom-right (default: keep the current one)
      --say-sticky              with --say: leave the message up until something replaces it or 'hv say --session <uuid> --clear' takes it down
      --session string          session UUID to target (required; printed by 'hv session start')
      --settle-timeout-ms int   with --wait: cap on waiting for the screen to stop changing, 0-5000 ms (default 2000)
      --wait string             after the action, wait until: stable | window:<name> | element:<name>[/<role>] | text:<text> | process:<name> (gone: before window/element/text waits for it to disappear). Use only when you would otherwise screenshot next — 'hv guide wait'
      --wait-app process        with --wait: only match this process (forgiving); a window wait then needs no name (server 4.3.28.0+)
      --wait-display int        with --wait/--observe: the display id the wait and observation are about — needed on a multi-display box with no focused window (not the action's own --display)
      --wait-exact              with --wait: match the name byte for byte instead of forgivingly
      --wait-max-depth int      with --wait element:/text:: tree depth one probe walks, 1-25 (server default 25 on 4.3.38.0+, 8 before; LibreOffice Calc cells need 12 on older servers)
      --wait-timeout-ms int     with --wait: how long the predicate may take to hold, 1-20000 ms (default 3000; raise it for app launches)
      --width int               with --observe window/screen: scale the image to this width, 1-4096 px (aspect ratio kept)
      --window string           with --element: only search this window — window id, or a title (resolved with window list)
      --x int                   x coordinate (display-local)
      --y int                   y coordinate (display-local)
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

