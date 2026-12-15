## hv input

Send mouse and keyboard input to a remote system

### Synopsis

Send mouse and keyboard input.

```
hv input click --session <uuid>  --display <id> --x 400 --y 300 [--button left|right|middle] [--clicks N] [--modifiers shift]
hv input click --session <uuid>  --element Save [--role button] [--app soffice] [--exact]  # click by accessibility name
hv input move --session <uuid>   --display <id> --x 400 --y 300
hv input drag --session <uuid>   --display <id> --point 100,100 --point 500,400 [--button left] [--duration-ms 1000] [--modifiers alt]
hv input scroll --session <uuid> --display <id> --x 400 --y 300 --dx 0 --dy -5
hv input type --session <uuid>   --text "hello"
hv input key --session <uuid>    --key Return [--modifiers ctrl,shift] [--hold-ms 1000]  # modifiers form a chord
hv input mouse-down --session <uuid> [--button left] [--display <id> --x 400 --y 300] [--timeout-ms 120000]
hv input mouse-up --session <uuid>   [--button left] [--display <id> --x 600 --y 300]
hv input key-down --session <uuid>   --key shift [--timeout-ms 120000]
hv input key-up --session <uuid>     --key shift
hv input release-all --session <uuid>
```

--modifiers on click/drag holds ctrl/alt/shift/meta for the whole gesture
(a shift-click, a ctrl-drag). --hold-ms on key keeps it down that long.

Press and release: mouse-down/key-down leave a button or key down until
mouse-up/key-up, release-all, or --timeout-ms without an input call. Held
state is per machine: every session and person on it shares it. The human
always wins: if someone releases what you hold, your next input is not sent
and exits 1 (ERR_AUTOMATION_INPUT_WAS_RELEASED) — take a screenshot and
repeat from the press. Run release-all when the run ends or the state is
unknown. A held letter auto-repeats on Linux, not on Windows.

--display takes an OS display id, not a guaranteed-0 index: list ids with
'hv system-info' (exactly one display is primary and listed first).

Input and screenshot run at agent privilege, not as the user: they follow
the active input desktop, so they reach the Windows UAC Secure Desktop (click
its Yes to elevate) and the login/lock screen, where hv exec has no session
('hv guide admin'). GNOME Wayland: while the HyperView extension is not
running, a locked desktop answers 409 session_locked — 'hv desktop unlock',
then retry.

--if-active-pid &lt;pid&gt; guards any input subcommand: the action runs only if
that PID owns the foreground window, else it fails (avoids typing/clicking
into the wrong window after focus shifts). Get the PID from 'hv window get'.

--say "&lt;text&gt;" puts that line on the remote screen while the input happens,
so the person watching knows what you are doing (needs ui.notify —
'hv guide narration').

--wait &lt;predicate&gt; / --observe &lt;target&gt; run after the input, in the same
request: wait until what you expect is there (or gone), then return a tree,
text, window list or screenshot. Use them when you would otherwise take a
screenshot next — after a click or key that opens, closes or submits
something, not after typing a word ('hv guide wait'):

```
hv input click --session <uuid> --element File --wait element:"Save As" --observe tree
hv input key --session <uuid> --key Return --wait gone:window:"Save As" --observe tree
```

Capabilities required: input.mouse for click/move/drag/scroll/mouse-down/
mouse-up, input.keyboard for type/key/key-down/key-up; click --element also
needs ui.read; release-all needs none. Press/release, --modifiers on
click/drag and --hold-ms need server 4.3.26.0+ (exit 78 below).

```
hv input [flags]
```

### Options

```
  -h, --help   help for input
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
* [hv input click](hv_input_click.md)	 - Send a mouse click (at coordinates, or on a named UI element)
* [hv input drag](hv_input_drag.md)	 - Drag the mouse along a polyline path
* [hv input key](hv_input_key.md)	 - Press a key, or a modifier chord
* [hv input key-down](hv_input_key-down.md)	 - Press one key and leave it down
* [hv input key-up](hv_input_key-up.md)	 - Release a key held by key-down
* [hv input mouse-down](hv_input_mouse-down.md)	 - Press a mouse button and leave it down
* [hv input mouse-up](hv_input_mouse-up.md)	 - Release a mouse button held by mouse-down
* [hv input move](hv_input_move.md)	 - Move the mouse cursor
* [hv input release-all](hv_input_release-all.md)	 - Release every key and button held on the system
* [hv input scroll](hv_input_scroll.md)	 - Scroll the mouse wheel
* [hv input type](hv_input_type.md)	 - Type a text string

