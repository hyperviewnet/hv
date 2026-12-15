---
name: hyperview
description: Drive HyperView remote desktop systems from the command line with the `hv` CLI — find and click UI elements by name via the accessibility tree, act and verify in one call with --wait/--observe, take screenshots, click and type, run shell commands, discover and launch installed applications, transfer files, and inspect windows and processes on remote machines. Use whenever the user wants to control, automate, test, or inspect a HyperView system or remote desktop: "take a screenshot of <system>", "click the button on <system>", "run this command on the remote machine", "open a drawing app on the system", "drive my HyperView system", "automate a QA flow on the desktop", "copy a file onto the system". NOT for helping a person on their own machine — that is a DesktopAgent support link (the desktopagent skill), never a server install.
allowed-tools: Bash(hv:*)
---

# Driving HyperView systems with `hv`

`hv` is the HyperView automation CLI. It connects to remote desktop **systems**
through the HyperView console and lets you observe and control them: find and
click UI elements by name via the accessibility tree, act and verify in one call
with `--wait`/`--observe`, screenshots, mouse/keyboard input, shell execution,
file transfer, and window/process inspection.

Systems here are machines the account already manages. If instead a *person*
needs help on *their own* computer, use a DesktopAgent support link
(`hv support create`, covered by the desktopagent skill) — do not suggest
installing the HyperView server on an end user's machine.

## 1. Authenticate and pick a system

```sh
hv auth status            # are we authenticated? which console / account?
hv auth login             # interactive: validate and save account UUID + API key
hv systems list           # list reachable systems (filter: --ip/--host/--os/--owner/--tag/--name)
hv inspect <system>       # details for one system (uuid or name)
```

Credentials are an `(account_uuid, api_key)` pair. If `HV_ACCOUNT_UUID` and
`HV_API_KEY` are set in the environment, every command works without ever
running `hv auth login` — `hv auth status` reports where the credentials come
from.

## 2. Sessions are the unit of control

Every observe/control command runs against a **session** on a system, and names
it with `--session <uuid>`. There is no default session: without the flag a
command exits 4.

```sh
hv session start <system> --task "<what you are here to do>" --json   # uuid at .data.session_uuid
hv session list                  # your open sessions
hv session get <session-uuid>    # details for one session
hv session end <session-uuid>    # close it when you're done
```

The human output of `hv session start` prints the uuid too. Write the literal
uuid on every command, not a shell variable: in most agent harnesses a variable
does not survive from one tool call to the next. Two systems means two sessions
and two uuids — keep track of which is which. Lost the uuid? Run
`hv session start <system> --task "…"` again: it returns the session already
open on that system.

`--task` is required: what you are there to do. It is stored on the session
record, so the guardian and anyone deciding an approval read your stated
purpose beside every action the session makes. A reused session keeps its first
task and reviewers judge your calls against it; when your task changes, start
again with `--new` to open a session for the new task.

When `hv session start` (or the `session_ensure` tool) says a newer hv is
available, run `hv upgrade` before doing anything else. It needs no credentials,
takes a few seconds, and refreshes this skill. If it fails because the binary is
root-owned, give the user the command it printed and continue with the current
version. If it says upgrade required (exit 10), stop and give the user the
command: this version cannot talk to the console.

See [references/sessions.md](references/sessions.md) for the full lifecycle and auth details.

## 3. Core loop: know the state → act with --wait/--observe → read the result

### Know the state

```sh
hv window list --session <uuid> --json      # focused window, dialog flag, pid
hv ui get-text --session <uuid> --focused   # the focused control's text
```

Check it before acting. `--if-active-pid <pid>` on any `hv input`
subcommand refuses the input if that pid no longer owns the foreground window
(pid from `hv window list` or the spawn response). On GNOME Wayland both need
the HyperView extension: `gnome_extension_unavailable` means the user must log
out and in again; `actual_pid` 0 means a GNOME Shell surface has the keys. A screenshot is for a visual
question the tree and window list cannot answer. `hv wait --session <uuid>
--wait window:Installer --observe tree` waits for a state no hv call triggered; it exits 0 when
unmatched, so a script must read `matched` from `--json`.

### Act and verify in one call: `--wait` / `--observe`

Pass `--wait` on any action whose effect you would otherwise check, and
`--observe` for the data you would check it with. When the observation answers
the question, do not take a screenshot. Not after typing a word or moving the
mouse — a plain action returns at once; a wait holds the response. One request
runs action → wait → settle → observe:

```sh
# shortcut → dialog (Linux): wait for the dialog, see what is in front
hv input key --session <uuid> --key s --modifiers ctrl,shift --wait window:Save --observe windows

# app launch: wait for its window, raise the timeout (hv flags before --)
hv spawn --session <uuid> --wait window:calculator --wait-timeout-ms 10000 --observe tree -- gnome-calculator

# no tree: click by pixel, still wait for what it opens
hv input click --session <uuid> --display <id> --x 320 --y 480 --wait window:Properties --observe tree

# fallback, no predicate to name: a Windows 11 menu flyout (below)
hv input click --session <uuid> --element File --wait stable
```

Display ids are OS handles, not indexes — when you do need one (multi-display
box, or coordinate input), read the id from `hv system-info`; there is no
implicit `0`.

- **A launch is already in front on server 4.3.27.0+.** A GUI program started
  with `hv spawn --session <uuid> --program` comes back with `window_id`/`focused` (in `--json`)
  once its first window appears, and that window has been raised — no click to
  focus it. `--wait window:` is still how you wait for it to be *ready*. The
  spawn request's `bring_to_front: false` launches without taking focus.
- **Predicates mean done:** `window:<title or process>`,
  `element:<name>[/<role>]`, `text:<text>` (element names *and values* — a
  calculator display works), `process:<name>`, `gone:` before window/element/text.
  `stable` (screen stopped changing) is the fallback for a screen with no
  predicate to name, never a launch predicate. `window:<name>` is a
  case-insensitive substring of the *real* title or the process basename:
  `window:calc` catches `gnome-calculator`; LibreOffice 7.3's Save As dialog is
  titled "Save".
- **`--wait-app <process>` (server 4.3.28.0+)** scopes a window/element/text
  wait to one process, so `--wait window:Firefox --wait-app firefox` cannot
  match a Safari tab titled "Firefox". With it, `--wait window` needs no name:
  `--wait window --wait-app CoreServicesUIAgent` catches an untitled macOS
  dialog. Not for `process:` or `stable`.
- On server 4.3.21.0 (Windows), items of a menu or popup that lives in its own
  window — Windows 11 / WinUI flyouts such as Notepad's File menu — exist only
  while the menu is open, and even then are not visible to `element:`/`text:` or
  to `--observe tree`, although `hv ui find` and `hv input click --session <uuid> --element` see
  them. Open the menu with `--wait stable`, then click the item by name.
  Flyouts like Search and Start take focus after the click returns: click with
  `--wait stable`, then type.
- On server 4.3.21.0 (Windows), a dialog owned by its application — Save as,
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
- **Observe what answers the question:** `text:<name>` or `tree` answers "did it
  work", `windows` answers "what is in front", `screen` only when the question is
  visual (`window` before `screen`). Images are written like `hv screenshot`
  (`--output <file>`, `--output -`, or a temp file), but `--json` embeds them and
  writes no `--output`.
- **Limits:** `--wait-timeout-ms` ≤ 20000 (default 3000),
  `--settle-timeout-ms` ≤ 5000 (default 2000), wait depth 25 (8 before 4.3.38.0),
  observe depth 8 (Calc cells need 12).
- **Multi-display box with nothing focused:** add `--wait-display <id>`, or
  stable/screen/window/windows answer `display_ambiguous`. A `window:` wait and
  window-control actions scope themselves.
- **Don't send input while your own wait is in flight** — the server doesn't
  queue it. Depth: `hv guide wait`.

### Read the result

```sh
hv input key --session <uuid> --key Return --wait gone:window:Save --observe windows --json \
  | jq -c '[.data.wait.matched, (.data.observe.windows[] | select(.is_focused) | .title)]'
# [true,"Untitled 1.odt - LibreOffice Writer"]
```

`true` and the document in front: the dialog closed — carry on, no screenshot.
**A timeout exits 0** (`not matched … (timeout)`, `matched: false`) with the
observation: read it before retrying — it usually shows what is in front instead.

For a visual question, `hv screenshot --session <uuid> --output screen.png` (multi-display: pass
`--display`; the error lists the ids).

Every screenshot response carries `session_state` read atomically with the
frame (`logged_in` / `locked` / `logged_out` / `unknown`) — a black frame from
a locked session is self-describing; unlock it with `hv desktop unlock` (GNOME
Wayland exception: §4). The
exception: a `locked` frame **showing a UAC dialog** is the Windows Secure
Desktop — click its **Yes**, do not unlock (§4, "Admin work and elevation").
`--region x,y,w,h` crops the frame server-side when you only need a corner.

## 4. Running commands: hv exec and hv spawn

```sh
# Run a command and read its result; --json wraps stdout/stderr/exit_code
hv exec --session <uuid> --json -- ls -la /var/log
```

Two refusals to expect (server 4.3.28.0+). An OS dialog that appears during
`hv exec` (a macOS privacy prompt) ends it at once: `blocked_by` and
`prompt_text` say what is asked and the command did **not** run. The dialog
stays up and `hv window list` marks it as a dialog — tell the person what it
asks, or click its button by name if that is what they want, then re-run.
Keyboard input that types into a focused password field is refused with
`ERR_AUTOMATION_SECURE_INPUT`: character keys, Backspace/Delete and the paste
chords. Tab, Shift+Tab, Escape, Return, arrows, Home/End/Page keys, F-keys and
Ctrl/Alt/Win chords pass, so a key can submit or move focus out. The 409's
`context.reason` is `secure_input` (a password field) or `focus_unknown` (focus
could not be read: a frozen app, or a browser tree not built yet — retry after
`--wait stable`). `--allow-secure` (type/key/key-down) overrides it only when
the person asked you to type there.

**Long-running commands.** `hv exec` gives a command 30 s, and `--timeout`
raises that to 300. Past it hv exits **124** and the command may still be
running on the system — check before running it again. For a longer job, spawn
it with its output and exit status going to a file, wait for the status line,
then read the file:

```sh
hv spawn --session <uuid> -- 'make test > /tmp/job.log 2>&1; echo EXIT=$? >> /tmp/job.log'
hv exec --session <uuid> --until-success --poll 10s --for 30m -- 'grep -q ^EXIT= /tmp/job.log'
hv exec --session <uuid> -- 'cat /tmp/job.log'
```

`--until-success` re-runs the check every `--poll` (default 5s) until it exits
0, and exits 124 once `--for` (default 10m) runs out. Give a line with spaces
after `--` as ONE quoted argument: `hv exec --session <uuid> -- bash -c 'a && b'` is refused
(exit 1), because joining the args would lose your quotes.

On Windows, sleep with `Start-Sleep` or `ping -n`, not `timeout /t`.

### Admin work and elevation

hv's subsystems do not all run at the same privilege:

- **`hv exec` / `hv spawn` run as the interactive logged-in user,
  impersonated** — not elevated, spawn no more than exec. On Windows that is
  the UAC-filtered (standard) token even when the user is in Administrators, so
  admin operations (HKLM policy writes, `Set-LocalUser`, `net accounts`,
  `msiexec /qn` → 1625) return Access Denied. On Linux it is the plain user,
  with no PTY.
- **`hv screenshot` / `hv input` run at agent privilege** and follow the active
  input desktop — **including the Windows UAC Secure Desktop and the login/lock
  screen** (GNOME Wayland exception below).

To do elevated work on Windows, launch the target elevated (Start → "Run as
administrator", or `Start-Process -Verb RunAs` from `exec`), then `hv
screenshot` and `hv input click` the affirmative (**Yes**) button on the UAC
consent dialog. While it is up, `session_state` reads `locked` and the stderr
note fires, but the frame shows the dialog — it is a consent prompt, not a lock.
Click Yes; do **not** `hv desktop unlock`. Locate the Yes button from the
screenshot rather than assuming a fixed position.

- **Non-interactive self-elevation from `exec` is blocked**: `schtasks … /rl
  HIGHEST` + `/run`, or `Register-ScheduledTask -RunLevel Highest`, return
  Access denied (0x80070005). Use the RunAs + UAC-click path.
- **Console typing:** `hv input type` did not register in the elevated console
  (conhost) window tested. Bake the command into the elevated launch, redirect
  its output to a file, and read it back through exec (`hv exec --session
  <uuid> -- type <file>`). Reserve `input type` for GUI controls.
- **Login/lock screen:** `hv exec` returns "no interactive user session" (exit
  4), but `hv screenshot` / `hv input` still work — so you can drive the login
  screen itself. GNOME Wayland: while the HyperView extension is not running in the session, a locked desktop answers 409 `session_locked` to screenshot and input — unlock with `hv desktop unlock`, then retry for up to 10 s.
- **Linux:** with NOPASSWD sudo, `sudo -n <cmd>` runs unattended. Otherwise,
  when the person has given you the password, send it on stdin: `hv exec
  --session <uuid> --stdin "$PW" -- 'sudo -S <cmd>'`. Each exec is a fresh process with no tty,
  so sudo's password cache never carries over — send it every time.

`hv guide admin` has the same model.

## 5. Driving GUI apps: the accessibility tree first

Pixel-hunting (screenshot → find-by-eye → click-by-pixel → re-screenshot) is
the slowest part of GUI work. The accessibility tree replaces it for any app
that exposes one (GTK, LibreOffice, Win32/WinForms/WPF/UWP out of the box):

```sh
hv ui tree --session <uuid> --app gnome-calculator     # what does the app expose?
hv ui find --session <uuid> --name Save --role button  # locate a control
hv input click --session <uuid> --element Save         # find + click its center
hv input drag --session <uuid> --from-element Firefox --to-element Applications --window Firefox --from-role image --to-role image  # drag by name
```

- Elements carry a normalized role (`button`, `menu_item`, `edit`, `tab_item`, …),
  display-local bounds, and an opaque id for `get-text`.
- **Name matching is forgiving:** case, whitespace, a trailing `…`/`...` and
  mnemonics (`Save _As`) are ignored, and the best rank wins — exact, then prefix,
  then substring (`hv ui find` shows it in the MATCH column) — so `--name "save as"`
  finds "Save As…". Add `--exact` for byte-for-byte. `--app` is a case-insensitive
  substring of the process or executable name (`msedge`, `soffice`), not the
  window title; on Windows only the app's first top-level window is searched,
  `--window <id>` for another. Roles accept platform synonyms (`push_button`,
  `menuitem`, `checkbox`). When `hv input click --session <uuid> --element` says a name is
  ambiguous, narrow with `--role`/`--app`/`--window` or `--exact`. A refused
  click names the element that is really there; use `hv ui at-point` or
  coordinates from a screenshot.
- **Browsers:** their chrome repeats names (Firefox: "Close" on menu bar and
  tab strip): give `--role` and `--window`, or use coordinates from the
  candidates a refused click lists.
- Menu items are exposed **without opening the menu** — `hv ui find --session <uuid> --name "Save As..."`
  works directly.
- Qt apps need `QT_ACCESSIBILITY=1`, Electron apps `--force-renderer-accessibility`
  (set via `hv spawn`'s environment). An app with no tree is reported clearly —
  fall back to pixel clicks for those.
- Password-role element values always read as `[redacted]`.

When the tree can't help, cut round-trips these ways:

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
  you; no `/proc` digging needed). Wait for its window in the same call (section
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

**Say why, where it isn't obvious.** Add `--intent` to a screenshot to say what
you expect to see (`"expect File menu open"`), and to an `exec` when the
command's purpose wouldn't be clear to someone reading the session's action log.
Nothing else needs one.

```sh
hv screenshot --session <uuid> --intent "expect the Save As dialog open"
hv exec --session <uuid> --intent "checking the agent version before the upgrade" -- hv --version
```

The note is recorded on the session's action log and shown to the people who own
the system; it never reaches the remote machine. It is optional everywhere, and
is capped at 500 characters.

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

### Press and release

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

## What you can do

- **Screen & input** — `hv screenshot --session <uuid> [--no-cursor]`, `hv input click|type|key|scroll|drag|move` (key names are forgiving: `enter`, `esc`, `del`, `pgdn`, `f5`, any casing all parse); `hv input mouse-down|mouse-up|key-down|key-up|release-all` hold input across calls
- **Wait & observe** — `--wait <predicate> --observe <target>` on input, `clipboard set`, `exec`, `spawn` and window control acts and verifies in one call; `hv wait` runs it alone
- **UI elements** — `hv ui find|tree|get-text` reads the accessibility tree (forgiving name match, `--exact` to opt out); `hv input click --session <uuid> --element NAME` clicks by name
- **Shell** — `hv exec --session <uuid> -- <cmd>` (command), `hv exec --session <uuid> --program -- <prog> [args…]` (no shell, exact argv — best for quoted/multi-token payloads), `hv exec --session <uuid> --language <lang> --script …` (script); `hv spawn …` backgrounds the same three modes
- **Apps** — `hv apps list --session <uuid> [--filter S] [--category C]` discovers what's launchable (launcher registry, not package noise); each entry's `launch.spawn_argv` feeds `hv spawn --session <uuid> --program` verbatim
- **Files** — `hv file put|get|list|stat|copy|move|delete|mkdir|append`
- **Inspect** — `hv process list|get`, `hv window list|get|focus|move|resize|minimize|maximize|restore|close`, `hv clipboard get|set`
- **Narrate** — `hv say --session <uuid> "<text>" [--sticky] [--position <anchor>]` shows a note on the remote screen, `hv say --session <uuid> --clear` removes it; action commands take `--say "<text>"` to caption themselves
- **Desktop session** — `hv desktop login|logout|lock|unlock` controls the *remote* interactive session: `unlock --password-stdin` clears a locked session for the logged-in user (no username), `login` starts one from the login screen. This is distinct from `hv auth login`, which logs the CLI in to the console.

Full reference: [references/commands.md](references/commands.md).
Runnable example: [templates/act-and-verify.sh](templates/act-and-verify.sh).

## When the system does not answer

- `ERR_AUTOMATION_SYSTEM_RECONNECTING` (exit 6): nothing was sent; hv already
  waited and retried for 90s. Check the system, try later.
- `ERR_AUTOMATION_SYSTEM_UNREACHABLE` (exit 6): nothing ran (or a read failed);
  safe to try again. On an action the console did not mark
  `dispatched: false`, hv cannot know that, and exits 11 as below.
- `ERR_AUTOMATION_OUTCOME_UNKNOWN` (exit **11**, `dispatched: "unknown"`): the
  action was sent and no answer came back — it may or may not have run. Look
  (screenshot, `hv ui find`, `hv file stat`) before repeating it. hv's own
  deadline on an action exits 11 too; on a read it exits 7, safe to repeat.

## Capabilities are policy-gated

An account policy can grant or deny capabilities (shell exec, file write, etc.) per
key/session. Check what a session may do:

```sh
hv capabilities check --session <uuid>
```

The output has three states: `granted` (usable now), `approval_required` (see
below), and `denied`. If a command returns a permission error, that capability
isn't granted — tell the user rather than retrying blindly.

**Exit 3 with `ERR_AUTOMATION_OS_PERMISSION_MISSING`** is different: the remote
OS (macOS privacy settings, Wayland portal) is blocking HyperView — not a
HyperView policy, and not retryable. Workarounds (e.g. `screencapture` via exec)
hit the same wall. Stop and tell the user which setting (`context.os_setting`) a
person at the machine must enable; `hv session start` / `hv inspect` show
`os_permissions` up front.

## Approvals

Some capabilities your key is granted are set to *Guardian* or *Human approval*
by the account's capability policy: the account's guardian or a person must say
yes first. An exact-call approval covers that one call; a capability approval
covers every call until the grant expires. Each request's output says who is
reviewing it. A tool call that hits the gate exits **9**
and names the capability; `hv capabilities check` lists them under
`approval_required` up front.

Approvals belong to your **API key + the system**, not to a session — a grant
survives the session that triggered it, so if yours idles out while you wait,
reopen it and retry.

Ask about the **exact call**, not the capability. Re-run the blocked command
with `--request-approval` and the approver reads your real command line
instead of a code — vague blanket asks are what get denied:

```sh
hv exec --session <uuid> --request-approval \
    --approval-reason "Building the release for ticket OPS-4821" -- ./build.sh
hv approvals wait <approval-uuid>    # blocks; 0 approved, 3 denied/revoked, 1 expired/timeout
hv exec --session <uuid> -- ./build.sh         # re-run the SAME command
```

The flag works on `hv exec`, `spawn`, `file` writes, `clipboard set` and
`desktop` auth, is inert when the call is allowed, and still exits 9 (the call
did not run). For a whole capability, or when `hv session start` itself exits 9
naming `session.open`, ask blanket instead:

```sh
hv approvals request --system <name-or-uuid> shell.exec file.write \
    --reason "Installing the build toolchain for ticket OPS-4821"
```

`--reason` / `--approval-reason` is shown verbatim to whoever reviews the request,
the account's guardian or a person — write it for them (what you're about to do
and why), not as an API note. `--intent`
rides the approval request too and is recorded on the approval row, so the reviewer
reads the same note your calls carry — keep the two consistent. On approval, read
what was granted: one use of this exact call, this exact call, or all calls of the
capability.

A denial or revocation is final, whether the guardian or a person made it: report
it to whoever asked for the work and stop. Don't re-request the same capability or look for another route to
the same effect. Depth: `hv guide approvals`.

## Provisioning new VMs

hv does not create VMs — your infrastructure tool does. Hand it the HyperView
server install command (`hv provision install-command --os <os> --ephemeral 2h`,
ideally as first-boot data). Each run mints a short-lived, one-install token
(`--ttl`, `--installs` for templates); `--ephemeral` lets the console retire a
throwaway system once it is offline. Then
`hv systems wait --token <uuid> --online` before `hv session start` (by
`--token` or `--ip`: cloud host names are FQDNs); a failed install ends the
wait early with the installer's step and reason, and `hv provision installs
--token <uuid>` lists every run. A headless VM has no desktop
session until `hv desktop login`: create its user with `--format cloud-init
--os-user <name> --os-password-stdin` (the password lands in
user-data). Teardown: end your session, destroy the VM,
`hv systems retire --token <uuid> --wait`. Depth: [references/provisioning.md](references/provisioning.md), `hv guide provision`.

## Discover more on demand

This file is a starting point, not the whole manual. The CLI is self-describing —
prefer asking it over guessing flags:

- `hv guide [topic]` — AI-oriented guidance (`sessions`, `capabilities`, `approvals`, `wait`, `narration`, `provision`, `admin`, `output`, `auth`, …)
- `hv examples [command]` — curated, runnable examples
- `hv <command> --help` — flags and usage for any command
