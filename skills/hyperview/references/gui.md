# GUI details: held input, narration, Windows menus and dialogs, no tree

Moved out of SKILL.md to keep it short; SKILL.md links to each part. The
core loop (know the state → act with `--wait`/`--observe` → read the result)
and the accessibility tree are in SKILL.md sections 3 and 5.

## More on the tree

- **Browsers:** their chrome repeats names (Firefox: "Close" on menu bar and
  tab strip): give `--role` and `--window`, or use coordinates from the
  candidates a refused click lists.
- Menu items are exposed **without opening the menu** — `hv ui find --session <uuid> --name "Save As..."`
  works directly.
- Qt apps need `QT_ACCESSIBILITY=1`, Electron apps `--force-renderer-accessibility`
  (set via `hv spawn`'s environment). An app with no tree is reported clearly —
  fall back to pixel clicks for those.
- Password-role element values always read as `[redacted]`.

## When the tree can't help

- **For bulk or data work, prefer the programmatic path.** Building a file and
  opening it beats typing into a GUI. To populate a spreadsheet, write the
  `.csv`/`.ods` with `hv file put` (or generate it with an `hv exec` script, or a
  headless `soffice` macro) and open that — seconds, not minutes. Reserve
  screen+input for genuinely interactive UI.

- **Don't guess app names — discover them.** `hv apps list` enumerates the
  system's launcher registry (freedesktop `.desktop` entries on Linux; Start
  Menu / App Paths / AppX on Windows) — only things a user could launch, with
  a ready-to-use launch command. Asked for "a drawing app" with no name given?
  Two calls, no `exec which` probing loop:

  ```sh
  hv apps list --session <uuid> --filter draw --json      # -> launch.spawn_argv
  hv spawn --session <uuid> --program -- /usr/bin/libreoffice --draw
  ```

  Feed `launch.spawn_argv` to `hv spawn --session <uuid> --program` verbatim (first token is the
  program, the rest are args). `--filter` matches name + program basename;
  `--category Graphics|Office|…` finds candidates by role (Linux). Listed
  doesn't guarantee launchable (licensing/GPU may block); absent from the list
  is a strong signal it isn't installed. Spawning a Windows `appx` entry
  returns the launcher's pid, not the app's — confirm with `hv window list`.

- **Launch a GUI app with `hv spawn`** — it runs in the user's desktop session and
  appears on their display automatically (`DISPLAY`/`XAUTHORITY` are injected for
  you; no `/proc` digging needed). Wait for its window in the same call (SKILL.md section
  3; 4.3.27.0+ waits up to 5 s for a `--program` window):

  ```sh
  hv spawn --session <uuid> --wait window:calc --wait-timeout-ms 15000 --observe tree -- soffice --calc
  ```

- **Type into a search or autocomplete box slowly, and wait for the text.** The
  box can swallow a burst of keystrokes after the first one while it fetches
  suggestions, so a fast `hv input type` loses characters. Pace it and confirm:

  ```sh
  hv input type --session <uuid> --text "quarterly report" --delay-ms 30 --wait text:"quarterly report"
  ```

  For long text, paste it through the clipboard instead (next item).

- **Enter a lot of text via the clipboard,** not per-keystroke typing:

  ```sh
  cat data.tsv | hv clipboard set --session <uuid> --stdin
  hv input key --session <uuid> --key v --modifiers ctrl    # Ctrl+V to paste
  ```

- **Read state back by copying it,** instead of screenshotting to verify:

  ```sh
  hv input key --session <uuid> --key a --modifiers ctrl    # select all
  hv input key --session <uuid> --key c --modifiers ctrl    # copy
  hv clipboard get --session <uuid>                         # now assert on the text
  ```

**Two paste traps to watch for:**
1. Pasting while a cell/field is in **edit mode** dumps the *entire* clipboard into
   that one cell. Make sure the target is selected (not being edited) first.
2. A plain-text paste into a spreadsheet pops a **Text Import** dialog you must
   confirm (`hv input key --session <uuid> --key Return`) before the data lands.

## Narrate on their screen

**Narrate on their screen, when someone is watching.** `--intent` speaks to the
system's owners in the log; `--say` speaks to the person at the desk, right now.
Action commands take `--say "<text>"` to show a short caption in a
HyperView-branded narration bar on the remote screen — one slot, replaced in
place, like subtitles:

```sh
hv input click --session <uuid> --element Save --say "Once the values are filled in, clicking Save"
hv exec --session <uuid> --say "Checking your network configuration" -- ip addr
hv say --session <uuid> --sticky "Installing the printer driver — takes about a minute"
hv say --session <uuid> --clear
```

Narrate in **attended** sessions — someone at the desk or watching a viewer —
and skip it on unattended automation boxes. Write ≤200 characters, present
tense, addressed to the person ("Opening your printer settings"), not
commentary about yourself. Consequential or invisible actions (exec, file
writes, spawns, window closes) deserve a `--say`; rapid-fire reads do not —
put one sticky `hv say` phase note up instead ("Reviewing your config files"),
and `hv say --session <uuid> --clear` when the work is done. `--say-sticky` keeps a ride-along
caption up through a long operation; `--say-position` hints placement, but the
person can drag the bar and their spot wins.

Mechanics: needs the `ui.notify` capability (view-only class — narrating while
observing is fine) and server/DesktopAgent **4.3.1.0+**. Older servers still
perform the action and report `message_displayed: false`; `hv say` exits 78.
Narration is best-effort — a message that cannot render never fails its
action. The bar is left out of your screenshots by default on every platform
(`hv screenshot --session <uuid> --include-narration` keeps it in, server 4.3.28.0+), but it
DOES appear in `hv ui tree` output as a panel named "HyperView Assistant";
ignore it there. GNOME's top bar and menus are in the tree too, as app `gnome-shell`. A sticky message auto-clears after 10 idle minutes, so a
crashed run doesn't leave stale text on someone's screen.

## Press and release

A click, a drag and a key are each one complete press-and-release. When the
task needs a modifier held for a click, a button held while you look, or a key
held across several calls, split them (server **4.3.26.0+**; older systems
exit 78):

```sh
# shift-click: the modifier is held for this one click
hv input click --session <uuid> --element A1 --modifiers shift

# drag with the button held: look before you let go
hv input mouse-down --session <uuid> --display <id> --x 100 --y 200
hv input move       --session <uuid> --display <id> --x 400 --y 200
hv screenshot --session <uuid>
hv input mouse-up --session <uuid>

# hold shift across keys: extend a selection five rows
hv input key-down --session <uuid> --key shift
for i in 1 2 3 4 5; do hv input key --session <uuid> --key Down; done
hv input key-up   --session <uuid> --key shift
```

- **Held state is per machine**, not per session: every session and person on
  the system shares it.
- **The human always wins.** If someone at the machine (or in a viewer)
  releases what you hold, your next input is not sent and exits 1 with
  `ERR_AUTOMATION_INPUT_WAS_RELEASED`. **Check the state with `hv window list`
  and repeat from the press.** With `reason: timeout` the hold outlived `--timeout-ms` (default
  120000, max 300000; every mouse/keyboard call restarts it) — send a longer one.
- **Run `hv input release-all` when the run ends** or whenever you do not know
  what is held. It needs no capability and prints what it released.
- **A held letter auto-repeats on Linux, not on Windows.** `--hold-ms N` on
  `hv input key` holds a chord for N ms (≤10000) in one call.

`--key` on key-down/key-up is one name (`shift`, `ctrl`, `Return`, `a`), never a
chord. mouse-down/mouse-up take `--display/--x/--y` together or not at all
(without them they act where the pointer is). Over MCP these are
`input_mouse_down|mouse_up|key_down|key_up|release_all` in the `hold` toolset.

## Windows flyouts and owned dialogs

On server 4.3.21.0 (Windows), items of a menu or popup that lives in its own
window — Windows 11 / WinUI flyouts such as Notepad's File menu — exist only
while the menu is open, and even then are not visible to `element:`/`text:` or
to `--observe tree`, although `hv ui find` and `hv input click --session <uuid> --element` see
them. Open the menu with `--wait stable`, then click the item by name.
Flyouts like Search and Start take focus after the click returns: click with
`--wait stable`, then type.

On server 4.3.21.0 (Windows), a dialog owned by its application — Save as,
Open, Print, message boxes — is not in the window list, so `window:NAME` never
matches it and, while it has focus, there is no scope window: a multi-display
box answers `display_ambiguous` and `--observe tree` does not describe the
dialog. Wait for one of the dialog's controls instead and name the display:

```sh
hv input click --session <uuid> --element "Save as" --role menu_item --wait 'element:File name:/edit' \
    --wait-display 0 --observe 'text:File name:/edit'
hv input key --session <uuid> --key escape --wait 'gone:element:File name:' --wait-display 0
```

On Linux, dialogs are ordinary windows and `window:` works.
