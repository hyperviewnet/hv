---
name: hyperview
description: Drive HyperView remote desktop systems with the `hv` CLI or the HyperView MCP tools — find and click UI elements by name via the accessibility tree, act and verify in one call with --wait/--observe, take screenshots, click and type, run shell commands, discover and launch installed applications, transfer files, and inspect windows and processes on remote machines. Use whenever the user wants to control, automate, test, or inspect a HyperView system or remote desktop: "take a screenshot of <system>", "click the button on <system>", "run this command on the remote machine", "open a drawing app on the system", "drive my HyperView system", "automate a QA flow on the desktop", "copy a file onto the system". NOT for helping a person on their own machine — that is a DesktopAgent support link (the desktopagent skill), never a server install.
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

## Which way in: `hv` or the HyperView tools

- **`hv` is installed and signed in** (`hv auth status` exits 0): use it. The
  rest of this file is written for it.
- **Otherwise, if HyperView MCP tools are offered** (`session_ensure`,
  `screenshot`, `exec`, …): use the tools, and do not install hv unless the
  user asks. The guidance below still applies; map the names:
  `hv session start` → `session_ensure`, `hv session end` → `session_end`,
  `hv systems list` → `systems_find` (no name lists them all),
  `hv input click` → `input_click`, `hv ui find` → `ui_find`,
  `hv file put` → `file_put`. Flags are arguments: `--wait` → `wait`,
  `--observe` → `observe`, `--session <uuid>` → `session`, `--task` → `task`.
  Two flags have no argument. For `--new`, call `session_end`, then
  `session_ensure` with the new task. For `--allow-secure`, ask the person to
  type the password themselves.
  Provisioning, support links, held input and file listing need hv.
- **Neither:** tell the user to sign in to the HyperView server in their
  client's MCP settings, or to install hv and run `hv auth login`.

Do not mix the two in one task: they can be signed in with different API
keys, and a session opened by one key does not work for another.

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
record and shown to the system's owners beside every action the session makes.
A reused session keeps its first task, and keeps working when your task
changes.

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

# fallback, no predicate to name: a Windows 11 menu flyout (references/gui.md)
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
- **Windows server 4.3.21.0:** menu flyouts (Windows 11 / WinUI) and dialogs
  an application owns (Save as, Open, Print, message boxes) are invisible to
  some waits — how to wait for them: [references/gui.md](references/gui.md#windows-flyouts-and-owned-dialogs).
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
- Browsers, menus, Qt and Electron apps, password fields:
  [references/gui.md](references/gui.md#more-on-the-tree).

When the tree can't help — bulk data, finding an app to launch, a search box
that drops keys, entering or reading text through the clipboard, paste traps —
see [references/gui.md](references/gui.md#when-the-tree-cant-help). In short: build
a file and open it rather than typing data into a GUI, and find apps with
`hv apps list --session <uuid> --filter <word> --json`, then feed an entry's
`launch.spawn_argv` to `hv spawn --session <uuid> --program` verbatim.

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

**Narrate on their screen** when someone is watching: `--say "<text>"` on an
action, or `hv say` — when, how and the mechanics:
[references/gui.md](references/gui.md#narrate-on-their-screen).

**Press and release.** A modifier held for a click, a mouse button held while
you look, a key held across calls (`hv input mouse-down|mouse-up|key-down|key-up|release-all`,
server 4.3.26.0+): [references/gui.md](references/gui.md#press-and-release).

## What you can do

Every command group and its flags — screen and input, wait/observe, `hv ui`,
`hv exec`/`spawn` (command, `--program` and `--script` modes), `hv apps`,
`hv file`, `hv window`/`process`/`clipboard`, `hv say`, `hv desktop` — is in
[references/commands.md](references/commands.md). `hv desktop login|unlock`
drives the *remote* desktop session; `hv auth login` logs the CLI in.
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

An account policy grants or denies capabilities (shell exec, file write, etc.)
per key. The console decides when a call is made; there is nothing to check
first. A refused call says what happened:

- **Exit 3** (`ERR_AUTOMATION_CAPABILITY_DENIED`): this key may not do this.
  Tell the user; don't look for another way to the same effect.
- **Exit 9** (`ERR_AUTOMATION_APPROVAL_REQUIRED`): the call needs an approval —
  see [Approvals](#approvals).

`hv capabilities check --session <uuid>` reports what a session may do
(`granted`, `approval_required`, `denied`), for answering the user or reading a
refusal.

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
and names the capability.

Approvals belong to your **API key + the system**, not to a session — a grant
survives the session that triggered it, so if yours idles out while you wait,
reopen it and retry.

If the session was opened for another task, start it again with `--new` and
the current task before you request: the approver reads the session's task.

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
`desktop` auth: pass it when you re-run a blocked call. It still exits 9 (the
call did not run). For a whole capability, or when `hv session start` itself
exits 9 naming `session.open`, request by code instead:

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
