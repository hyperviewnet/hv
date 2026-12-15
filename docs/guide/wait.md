# Post-action wait and observe

Printed by `hv guide wait`.

Actions that open, close, launch or submit something take two optional
flags, run on the target system inside the same request:

```
action → --wait PREDICATE → settle → --observe TARGET → one response
```

WHEN. Pass --wait on any action whose effect you would otherwise check (a
menu or dialog opening, a submit or close, an app launch), and --observe for
the data you would check it with. When that answers the question,
do not take a screenshot. Not after typing a word or moving the mouse: a
plain action returns at once, a wait holds the response until the predicate
holds and it settles.

On: hv input click|move|drag|scroll|type|key, hv clipboard set, hv exec,
hv spawn, hv window focus|move|resize|minimize|maximize|restore|close.
'hv wait' runs the same phase with no action in front, for a trigger that was
not an hv call (an app an exec script started, a dialog that appears alone).

PREDICATE (--wait) — pick the one that means "done" for your step:

```
window:NAME             a window whose title (or process name) matches appears
element:NAME[/ROLE]     an accessibility element appears (a button, a field, a dialog control)
text:TEXT               an element whose name OR VALUE matches — a calculator
                        display or an edit box works
process:NAME            a process is running
gone:window:… gone:element:… gone:text:…    it disappears
stable                  the screen stopped changing — a fallback only
```

--wait-app PROCESS (4.3.28.0+) scopes window:/element:/text: to one process and lets
a window wait omit its name — 'hv wait --wait window --wait-app CoreServicesUIAgent'
catches an untitled dialog. Not for process: or stable.
stable is not a launch predicate: a window saying "Launching…" is perfectly
stable. For a launch wait for the app's window (window:) or its splash going
(gone:text:"Loading" — which also holds before the splash has appeared, so
prefer window: when you know the title), and raise --wait-timeout-ms.

On server 4.3.21.0 (Windows), items of a menu or popup that lives in its own
window — Windows 11 / WinUI flyouts such as Notepad's File menu — exist only
while the menu is open, and even then are not visible to element:/text: or to
--observe tree, although hv ui find and hv input click --element see them.
Open the menu with --wait stable, then click the item by name.

On server 4.3.21.0 (Windows), a dialog owned by its application — Save as,
Open, Print, message boxes — is not in the window list, so window:NAME never
matches it and, while it has focus, there is no scope window: a multi-display
box answers display_ambiguous and --observe tree does not describe the dialog.
Wait for one of the dialog's controls instead and name the display:

```
hv input click --session <uuid> --element "Save as" --role menu_item --wait 'element:File name:/edit' \
    --wait-display 0 --observe 'text:File name:/edit'
hv input key --session <uuid> --key escape --wait 'gone:element:File name:' --wait-display 0
```

On Linux, dialogs are ordinary windows and window: works.

Names match forgivingly — case, whitespace, a trailing "…", mnemonics — and
the best rank wins (exact, prefix, substring); --wait-exact compares byte for
byte. Window predicates match the REAL title: LibreOffice 7.3's Save As
dialog is titled "Save". Quote an element name holding a '/':
element:"and/or"/check_box.

TARGET (--observe) — prefer tree or text; window before screen:

```
tree                    accessibility tree of the scope window, as 'hv ui tree'
text:NAME[/ROLE]        one element's text, as 'hv ui get-text'
windows                 the window list, as 'hv window list'
window                  a screenshot cropped to the scope window
screen                  a screenshot of the scope display (largest)
```

--observe without --wait waits for stable first. Images go where 'hv
screenshot' puts them: --output FILE, --output - for raw bytes on stdout,
else a temp file whose path is printed.

THE RESULT. The action's line, one wait line, then the observation:

```
wait window:"Save" → matched "Save" (exact, 1 match) in 640 ms, settled
wait window:"Nope" → not matched after 3000 ms (timeout)
```

A timeout is not an error: the action ran, hv exits 0, and the observation is
still there. On matched:false READ THE OBSERVATION before retrying — it
usually shows a different title, or an app still loading. A reason
(display_ambiguous, display_not_found, capture_failed, no_accessibility, …)
is printed, not fatal. --json prints the full response.

LIMITS. --wait-timeout-ms ≤ 20000 (default 3000). --settle-timeout-ms ≤ 5000
(default 2000; --no-settle skips settling). --wait-max-depth 1-25 (default
25; 8 before 4.3.38.0). --observe-max-depth 1-25 (default 8; LibreOffice
Calc cells need 12, browser pages need 25).

MULTIPLE DISPLAYS. With no focused window, stable/screen/window/windows answer
reason display_ambiguous unless the action itself carried a display id (the
mouse --display) or you pass --wait-display N. An id the box lacks answers
display_not_found with no capture. Window-control actions scope to their own
window, and a window: wait scopes to the window it matched, so neither needs a
display — on a two-display Windows box where a spawned app does not take
focus, 'hv spawn --wait window:notepad --observe window --program --
notepad.exe' works with nothing focused.

ONE THING AT A TIME. Do not send input while your own wait is in flight: the
server does not queue input behind a wait. This matters for MCP clients that
issue tool calls in parallel — send the next action after the wait returns.

MCP. The tools take these same strings: wait: "gone:text:Loading", observe:
"tree", with wait_app / wait_timeout_ms / wait_max_depth / observe_max_depth beside them.
The remaining knobs are on the standalone wait tool.

Worked examples:

```
# menu → dialog (Linux): pick the item, wait for its dialog, read the dialog's controls
hv input click --session <uuid> --element "Save As" --role menu_item --wait window:Save --observe tree

# menu → dialog (Windows): open the menu, pick the item, wait for a dialog control
hv input click --session <uuid> --element File --wait stable
hv input click --session <uuid> --element "Save as" --role menu_item --wait 'element:File name:/edit' \
    --wait-display 0 --observe 'text:File name:/edit'

# dialog → dismissed: confirm, wait for the dialog to close, see what is left
hv input key --session <uuid> --key Return --wait gone:window:Save --observe windows

# app launch: start it, wait for its window, read what it exposes
# (hv flags go before --; everything after it is the remote command)
hv spawn --session <uuid> --wait window:calculator --wait-timeout-ms 10000 --observe tree --program -- gnome-calculator
```

CAPABILITIES. Each kind adds its read capability to the action's own, checked
before the action runs: window: and windows need window.read; element:,
text: and tree need ui.read; process: needs process.read; window and screen
need screen.read; stable needs nothing. Needs server 4.3.21.0+ (older systems
exit 78).
