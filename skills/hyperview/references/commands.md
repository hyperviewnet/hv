# `hv` command reference

Every command accepts `--help` for full flags and examples. Output defaults to
human-readable text; most commands accept `--json` for a machine-parsable envelope.

## Auth & config

| Command | Purpose |
| --- | --- |
| `hv auth login` | Validate `(account_uuid, api_key)` and cache a JWT; interactive when env vars are unset, otherwise writes `~/.config/hv/config.yaml`. |
| `hv auth logout` | Clear the cached credentials/JWT. |
| `hv auth status` | Verify credentials and report their source, console, and account. |
| `hv upgrade [--check]` | Install the console's recommended hv over this one (sha256-checked), then refresh every recorded skill folder. No credentials. `--check` downloads nothing: exit 0 current, 1 update available, 10 upgrade required. A root-owned binary needs `sudo hv upgrade` or the install command it prints. |

Credentials are an `(account_uuid, api_key)` pair, resolved flag → env
(`HV_ACCOUNT_UUID` / `HV_API_KEY`) → config file. The console URL comes from
`--console-url` / `HV_CONSOLE_URL`. There is no separate "login state": with the
env vars set, every command works without ever running `hv auth login`.

## Systems

| Command | Purpose |
| --- | --- |
| `hv systems list [filters]` | List systems this key can reach. |
| `hv systems get <system-uuid-or-name>` | Look up one system (`FQDN:` follows `Host:` when the server reported one; `fqdn` in `--json`). |
| `hv systems wait (--host <exact> \| --ip <exact> \| --name <substr>) [--online] [--timeout 10m] [--interval 10s]` | Poll until a newly installed system registers (and is online, with `--online`), then print it like `hv systems get`. Several matches are all printed (a `--json` array). Timeout exits 1. |
| `hv inspect <system-uuid-or-name>` | Richer detail for one system (OS, displays, foreground window, capabilities). |

`hv systems list` filters (all AND-combine with each other and with pagination):

| Flag | Narrows by |
| --- | --- |
| `--name <substr>` | Case-insensitive **substring** across host name, FQDN, alias, and IP — use when you only remember part of it. |
| `--ip <ipv4>` | **Exact** IPv4 address — usually pinpoints one system. |
| `--host <name>` | **Exact** host name or FQDN (case-insensitive). |
| `--os <linux\|windows>` | OS family — reduces a large list by platform. |
| `--owner <uuid-or-email>` | The owner's systems (user UUID or email). |
| `--tag <name[:value]>` | Tag match; **repeatable**, and repeats are AND-combined (the system must carry every tag). |
| `--folder <uuid>` | A folder subtree. |
| `--online-only` | Only systems currently online (enforced client-side too, so it holds even against a console that ignores the query param). |
| `--limit <n>` | Cap the total rows returned. Without it the command follows the cursor and prints every match. |

To find one system in a large account: `--ip` / `--host` usually identify it
exactly; `--owner` and `--tag` narrow a group; `--os` reduces by platform.

A backend page holds at most 50 systems and `hv systems list` walks the
cursor, so an empty result means nothing matched in the account — not
"nothing matched in the first 50". If a run prints "more systems matched
than were shown", the list was capped by `--limit`; raise it or narrow.

`hv systems wait --token` or `--ip` is the reliable key for a fresh cloud VM:
`--host` is an exact match on the host name or FQDN, and GCE and most clouds
report `qa-vm-1.<zone>.c.<project>.internal`, so `--host <instance>` does not
match (pass the whole FQDN); Windows truncates NetBIOS names to 15 characters.
A new system can take one heartbeat interval (up to a minute) to show online.
A timeout names the install logs: `/var/log/hyperview-install.log`,
`C:\ProgramData\ReadyTech\HyperView\install.log`.

## Provisioning

Installs the **HyperView server** on a VM you create with another tool (hv
does not create VMs). Depth: [provisioning.md](provisioning.md).

| Command | Purpose |
| --- | --- |
| `hv provision keys [--all]` | Installation keys this API key may use: `NAME  FOLDER  OWNER  IN SCOPE  LAST INSTALL  UUID`. In-scope keys only by default; `--all` adds the rest. IN SCOPE = systems installed with it will be reachable by this key. LAST INSTALL = the newest installer run (`failed packages 3m ago`, `registered 2h ago`, `started 1m ago`, `-`). None in scope → exit 5 (the message counts out-of-scope keys and points at `--all`). |
| `hv provision install-command --os linux\|macos\|windows [--key <name\|uuid>] [--format command\|url\|cloud-init] [--ttl 1h] [--installs 1] [--label <text>] [--ephemeral <dur>] [--os-user <name> --os-password-stdin]` | Mint a provisioning token (every run mints a new one) and print its install command (default), URL, or a Linux `#cloud-config` block — nothing else on stdout. One stderr line names the token uuid. `--ttl` 5m–720h, `--installs` 1–500, `--ephemeral` 5m–720h = the console retires its systems once offline that long. Without `--key`: the only in-scope key, or exit 1 listing several. `--key` takes an out-of-scope key too and warns on stderr. cloud-init sets `package_update: true`; `--os-user <name> --os-password-stdin` (cloud-init only) also creates an OS user for `hv desktop login` — the password lands in user-data. |
| `hv provision tokens [--all]` | Tokens this API key minted: `TOKEN  KEY  STATUS  USED  EXPIRES  EPHEMERAL  LABEL  LAST INSTALL  SYSTEMS`. Default hides spent/expired/revoked ones. |
| `hv provision installs (--key <name\|uuid> \| --token <uuid>) [--limit 50]` | Installer runs, newest first (server 4.3.32.0+, kept 30 days): `WHEN  HOST  STATUS  STEP  REASON  TOKEN  SYSTEM`. STATUS is `started`, `failed` (STEP = download/packages/payload/service/register, REASON = the installer's words) or `registered`. Unknown key → exit 5, a shared name → exit 1 listing them, not allowed → exit 3; another key's token lists nothing. |
| `hv provision revoke <token-uuid>` | Stop a token installing; its systems are untouched. Already terminal = success. Unknown → exit 5. |
| `hv systems wait --token <uuid> [--online]` | Wait for the token's systems: the first for a 1-install token, all `--installs` otherwise. Stops early (exit 1) once failed runs plus systems found reach `--installs`, listing `install failed at <step>: <reason> (<host>, <when>)` and the log paths; `--json` puts `install_reports` (and `systems`) in the error details. A timeout lists the runs that never registered. |
| `hv systems retire (<system> \| --token <uuid>) [--wait] [--timeout 5m] [--interval 10s]` | Retire systems this key's tokens registered (only those — else exit 3): `retired <host> (<uuid8>): deleted\|pending delete`, refusals on stderr, exit 1 if any. `--wait` retries online refusals, never open sessions (`hv session end` first). |

The install URL is a credential until the token is spent or expired: anyone
holding it can register systems into the account. Keep it in the VM's startup
data, not in chat or logs. Exit codes: 5 no such key/token (or none
available), 3 an admin has not allowed automation to use that key, 1 several
keys share the name (they are listed; pass the uuid).

## Sessions

| Command | Purpose |
| --- | --- |
| `hv session start <system-uuid-or-name> --task TEXT` | Open a session, or return the one this key already has open there; prints its uuid (`--json`: `.data.session_uuid`). `--task` is required. `--task` states what you are opening it to do — stored on the session and read by the guardian and any human approver beside every action in it. Exits 9 naming `session.open` when the account gates opening sessions — request it, then start again. |
| `hv session list` | List your open sessions. |
| `hv session get <session-uuid>` | Details for one session. |
| `hv session end <session-uuid>` | Close a session. |

Every action command below requires `--session <uuid>`; there is no default session, and without the flag a command exits 4. The exceptions keep it optional: `hv inspect`, `hv session actions` and `hv approvals request`.

## Screen & input

Display ids are OS handles, **not** indexes — there is no implicit `0`. When a
command needs one, read the id (the primary display is listed first) from
`hv system-info`.

| Command | Purpose |
| --- | --- |
| `hv screenshot --session <uuid> [--display <id> \| --window <id>] [--region x,y,w,h] [--include-narration] [--output <file>]` | Capture the screen. With **neither** target, a single-display box auto-resolves; multiple displays return `ERR_AUTOMATION_DISPLAY_AMBIGUOUS` listing the ids. `--region` crops an image-local rectangle server-side before scaling. With no `--output` it writes a temp file and prints its path; `--output <file>` writes there (the extension selects the format when `--format` is omitted); `--output -` streams raw bytes to stdout. Format defaults to **webp**. The response's `session_state` (read atomically with the frame) explains a black frame (`locked` / `logged_out`) — on Windows `locked` may be the UAC Secure Desktop, which is captured and clickable (answer its dialog with `hv input click`, don't unlock); `display_power` reports DPMS where available. `--intent "<one line>"` records what you expect to see on the session's action log. |
| `hv input click --session <uuid> --display <id> --x <n> --y <n>` | Click at coordinates. `--display` is **required** (get it from `hv system-info`). |
| `hv input click --session <uuid> --element <name> [--role <r>] [--app <a>] [--window <id>] [--exact]` | Click a UI element by its accessibility name (matched forgivingly; `--exact` for byte-for-byte): runs a `ui find` and clicks the single match's center (zero or several matches fail without clicking — narrow with `--role`/`--app`/`--window` or `--exact`). It refuses, clicking nothing, when the element under the centre is a different control (exit 5; `--no-hit-test` overrides). `--wait`/`--observe` ride the click, not the find. Also needs `ui.read`. |
| `hv input type --session <uuid> --text "<text>"` | Type a string. For more than a few words, prefer the clipboard (see below) — it's one call, not one per keystroke. Into a focused password field the server refuses keyboard input that types (`ERR_AUTOMATION_SECURE_INPUT`, 4.3.28.0+; `context.reason` `secure_input`, or `focus_unknown` when focus cannot be read), while Tab, Escape, Return, arrows and Ctrl/Alt/Win chords pass; `--allow-secure` on type/key/key-down skips that, only when the person asked. Not into legacy console (conhost) windows — it did not register in the elevated console tested; use `exec`/`spawn`. |
| `hv input key --session <uuid> --key <name> [--modifiers ctrl,alt,shift,meta]` | Press a key, or a chord: every modifier is held while the key is clicked (a real Ctrl+S). |
| `hv input scroll` / `drag` / `move` | Scroll, drag, move the pointer (see each `--help`). `hv input drag --session <uuid> --from-element Firefox --to-element Applications --window Firefox --from-role image --to-role image` drags one element's centre onto another's — each end must match exactly one on-screen element; `--from-role`/`--to-role` narrow them, `--to-app`/`--to-window` put the drop target in another app. Not with `--point`/`--display`. |

**Key names are forgiving.** Canonical names: `Return` `Tab` `BackSpace` `Delete`
`Escape` `Space` `Insert` `Up` `Down` `Left` `Right` `Home` `End` `PageUp`
`PageDown` `F1`–`F24`, or a single character (`a`, `7`, `/`). Common aliases and
any casing also parse — `enter`→`Return`, `esc`→`Escape`, `del`→`Delete`,
`bksp`→`BackSpace`, `pgup`/`pgdn`, `ins`, `spacebar`, `f5`; single characters and
symbols are never aliased. `--key A` is Shift+a (a capital adds Shift unless
ctrl/alt/meta is in the chord); punctuation by name: `slash`, `period`, `comma`,
`minus`, …; `+` is `plus` (4.3.38.0+; before it `--key A` typed a and names were
refused). **Modifiers** are `ctrl` `alt` `shift` `meta` (`meta`
is the Super/Windows/Command key; `win`/`super`/`cmd`/`command`, `control`/`ctl`,
`option`/`opt` are accepted aliases). The `--modifiers` flag *is* the chord —
`hv input key --session <uuid> --key s --modifiers ctrl` sends **Ctrl+S**. Do not try to express a
chord as two separate key presses.

Every `hv input` subcommand accepts `--if-active-pid <pid>`: a guard that refuses
the input if that PID no longer owns the foreground window, so you don't click or
type into the wrong window after focus shifts. Get the PID from `hv window list`
(the focused window) or the spawn response, before the action.

## Post-action wait / observe

Every action that can open, close, launch or submit something — `hv input
click|move|drag|scroll|type|key`, `hv clipboard set`, `hv exec`, `hv spawn`,
`hv window focus|move|resize|minimize|maximize|restore|close` — takes these flags.
The server runs action → wait → settle → observe in the same request. Pass
`--wait` on any action whose effect you would otherwise check and `--observe` for
the data you would check it with; when the observation answers the question, do
not take a screenshot. Not after typing a word or moving the mouse. Needs server
4.3.21.0+ (older systems exit 78). Depth: `hv guide wait`.

| Flag | Meaning |
| --- | --- |
| `--wait <predicate>` | Wait until it holds: `window:<title or process>`, `element:<name>[/<role>]`, `text:<text>` (element name or value), `process:<name>`, `gone:window:…` / `gone:element:…` / `gone:text:…` (it disappears), or `stable` (screen stopped changing — the fallback for a screen with no predicate to name, never a launch predicate). Prefer a predicate that means done: `window:`, `element:`, `text:`, `gone:`. Names match forgivingly; quote an element name containing `/` (`element:"and/or"/check_box`). |
| `--wait-timeout-ms <n>` | Predicate budget, 1–20000 (default 3000; raise it for launches). |
| `--no-settle` / `--settle-timeout-ms <n>` | Skip settling / cap it, 0–5000 (default 2000). |
| `--wait-exact` | Match the predicate name byte for byte. |
| `--wait-app <process>` | Scope a window/element/text wait to one process (forgiving match); a `window` wait then needs no name — `--wait window --wait-app CoreServicesUIAgent` waits for an untitled dialog. Not for `process:`/`stable`. Server 4.3.28.0+ (older exit 78). |
| `--wait-max-depth <n>` | `element:`/`text:` probe depth, 1–25 (server default 25 on 4.3.38.0+, 8 before; LibreOffice Calc cells need 12 on older servers). |
| `--wait-display <id>` | The display the wait and observation are about — needed on a multi-display box with no focused window (else `display_ambiguous`); an id the box lacks answers `display_not_found`. Not the action's own `--display`. |
| `--observe <target>` | Return `tree` (accessibility tree of the scope window), `text:<name>[/<role>]` (one element's text), `windows` (window list), `window` (the scope window's image) or `screen` (the display's image). `text:`/`tree` answer "did it work", `windows` "what is in front", `screen` only a visual question; `window` before `screen`. Without `--wait`, the server waits for `stable` first. |
| `--observe-exact` / `--observe-max-depth <n>` | For `text:` (exact) and `tree`/`text:` (depth 1–25). |
| `--output <file\|->` / `--format png\|jpeg\|webp` / `--width` / `--height` | For `window`/`screen`: written like `hv screenshot` (temp file by default; format defaults to **png** or follows the `--output` extension; sizes 1–4096). On `hv window resize` the size flags are `--observe-width`/`--observe-height`. |

On server 4.3.21.0 (Windows), items of a menu or popup that lives in its own
window — Windows 11 / WinUI flyouts such as Notepad's File menu — exist only
while the menu is open, and even then are not visible to `element:`/`text:` or
to `--observe tree`, although `hv ui find` and `hv input click --session <uuid> --element` see
them. Open the menu with `--wait stable`, then click the item by name.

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

| Command | Purpose |
| --- | --- |
| `hv wait --session <uuid> (--wait <predicate> \| --observe <target>) [flags above]` | The same phase with no action in front — for something no hv call triggered (an installer an `exec` started, a dialog that appears on its own). After an hv action, put the flags on the action instead. |

Output: the action's own line, one wait line, then the observation:

```
Clicked menu_item "Save As…" at display 0 (212,148).
wait window:"Save" → matched "Save" (exact, 1 match) in 640 ms, settled
ROLE    NAME        VALUE  BOUNDS  ID
…
```

A predicate timeout (`not matched after 3000 ms (timeout)`) exits **0** with the
observation — read it before retrying. A `reason` (`display_ambiguous`,
`capture_failed`, …) is printed, not fatal. `hv exec` writes the wait line and
observation to stderr (stdout is the remote command's). `--json` prints the full
response. Put hv flags before `--`: `hv spawn --session <uuid>
--wait window:calculator --wait-timeout-ms 10000 --observe tree -- gnome-calculator`. Don't send input
while your own wait is in flight. Each wait/observe kind adds its read capability
(`window.read`, `ui.read`, `process.read`, `screen.read`; `stable` none), checked
before the action runs.

On server 4.3.27.0+ a GUI program launched with `hv spawn --session <uuid> --program` returns
`window_id` and `focused` (`--json`) and its first window is already in front —
the server waits up to 5 s for it before answering. `--wait window:` remains
the way to wait for the window to be ready. `bring_to_front: false` on the
spawn request opts out of raising it (refused with 409
`ERR_SYSTEM_ACTION_UNSUPPORTED_VERSION` on older servers).

## UI elements (accessibility tree)

Query the target's accessibility tree (Linux AT-SPI / Windows UI Automation)
instead of hunting pixels. Requires the `ui.read` capability.

| Command | Purpose |
| --- | --- |
| `hv ui find --session <uuid> --name <n> [--role <r>] [--app <a>] [--window <id>] [--limit <n>] [--exact]` | Find elements by name and/or role (at least one required). The name matches **forgivingly** — case, whitespace, a trailing `…`/`...` and mnemonics (`Save _As`, `&Save`) are ignored, and only the best rank is returned: exact, else prefix, else substring (the MATCH column / `match` field says which), so `"save as"` finds "Save As…". `--exact` compares name and app byte for byte. `--app` is a case-insensitive substring of the process or executable name (`msedge`, `firefox`, `soffice`), not the window title; on Windows only the app's first top-level window is searched — pass `--window <id>` for another. Roles accept platform synonyms (`push_button`, `menuitem`, `checkbox`, `textbox`); an unknown role is refused with the accepted list. `--limit` 1–200. Menu items match without opening the menu. |
| `hv ui tree --session <uuid> [--app <a>] [--window <id>] [--max-depth <n>] [--role <r> …]` | Depth-capped tree walk (default depth 8, max 25) as a flat list; ancestry is each element's `path` of `role:name` segments; `truncated` reports any cut. |
| `hv ui get-text --session <uuid> (--element-id <id> \| --focused)` | Read one element's text without a screenshot. |
| `hv ui at-point --session <uuid> --display <id> --x <n> --y <n>` | The element under a display-local point (the window there by z-order, then the element inside it), with its window, app and path — the check `hv input click --session <uuid> --element` runs at the centre before clicking. Nothing there prints `no element at` and exits 0. |

Each element carries: a normalized cross-platform `role` (`button`,
`toggle_button`, `check_box`, `combo_box`, `edit`, `text`, `menu`, `menu_item`,
`tab_item`, `list_item`, `table_cell`, `window`, `dialog`, … or `unknown`), its
exact `name`, display-local `bounds {x,y,width,height}` + `display_id` (feed the center
to `hv input click`, or let `hv input click --session <uuid> --element` do it), `states`, and an
opaque `id` for `get-text` (never parse it). Password-role element values are
always the literal `[redacted]`.

Coverage: GTK/LibreOffice and Win32/WinForms/WPF/UWP expose trees out of the
box; Qt needs `QT_ACCESSIBILITY=1`; Electron needs
`--force-renderer-accessibility`; an app that exposes nothing is reported
clearly — fall back to pixel clicks there.

## Shell

`exec` runs synchronously and returns the result; `spawn` launches in the
background and returns a pid. Both offer the same three modes — pick by the shape
of what you're running:

| Command | Purpose |
| --- | --- |
| `hv exec --session <uuid> [--json] -- <command> [args…]` | **command mode** (default): run a shell line (`<shell> -c "…"`, default: the target's native shell, `cmd` on Windows, `bash` elsewhere). The remote shell re-parses it; on Windows 4.3.38.0+ runs `cmd.exe /S /C "<line>"`, so quotes inside it survive. On 4.3.28.0+ an OS dialog during the run ends it: `blocked_by` + `prompt_text` (exit_code -1), the command did not run — answer the dialog, then re-run. |
| `hv exec --session <uuid> --program -- <program> [args…]` | **program mode**: run a program directly, no shell — `argv = [program] ++ args`, passed verbatim. |
| `hv exec --session <uuid> --language <lang> (--script '<body>' \| --script-file <file>) [--arg <a> …]` | **script mode**: an interpreter runs a multi-statement body (`python`, `bash`, `powershell`, `pwsh`, `cmd`). `--arg` is repeatable. |
| `hv spawn --session <uuid> -- <command> [args…]` | Background command mode (returns the pid). |
| `hv spawn --session <uuid> --program -- <program> [args…]` | Background program mode (no shell). |
| `hv spawn --session <uuid> --language <lang> (--script… ) [--arg …]` | Background script mode. |

Runs as the logged-in user, not elevated (SKILL.md §4).

`--` separates `hv` flags from the remote command. Program and script modes pass
what follows verbatim; command mode joins it with spaces into one line, so a line
with spaces goes after `--` as ONE quoted argument (`hv exec --session <uuid> -- 'bash -c "a && b"'`)
— more than one arg with a space inside one is refused with exit 1.

**Which mode?** command = a shell line *you* quoted yourself (simple, but quotes
and parens can be re-parsed by the remote shell); **program** = this exact binary
with these exact args, no shell — the right choice for precisely-quoted or
multi-token payloads; script = a multi-statement program in an interpreter.

```sh
# command mode mangles this (the shell re-parses the parens); program mode runs it verbatim:
hv exec --session <uuid> --program -- python3 -c 'print("x")'          # -> x
hv spawn --session <uuid> --program -- /usr/bin/notepad '/tmp/my file.txt'
```

Shared flags: `--cwd <dir>`, plus (exec only) `--stdin <string>` and
`--timeout <secs>`. A command gets 30 s, or up to 300 with `--timeout`; past it
hv exits **124** and the command may still be running.
`hv exec --session <uuid> --until-success [--poll 5s] [--for 10m] -- '<check>'` re-runs a check
until it exits 0 and exits 124 when `--for` runs out (not with `--wait`/`--observe`;
`--json` adds `attempts`) — for a longer job, spawn it writing its output and
`EXIT=$?` to a file and poll with `'grep -q ^EXIT= <file>'` (SKILL.md,
"Long-running commands"). See `hv exec --help` / `hv spawn --help` for the full set.

`--intent "<why this command>"` records one line on the session's action log for
the people who own the system — add it when the command's purpose wouldn't be
clear to someone reading that log. Optional, capped at 500 characters, and it
never reaches the remote machine. Every action command accepts it; only
`screenshot` and `exec` have a reason to use it. It rides an approval request
too, where it lands on the row the reviewer reads.

## Narration (on-screen messages)

Show the person at the remote desk what is happening, in a HyperView-branded
narration bar (one slot, replaced in place). Needs the `ui.notify` capability
and server/DesktopAgent 4.3.1.0+; on older servers the action still runs and
the response reports `message_displayed: false` (`hv say` exits 78).

| Command | Purpose |
| --- | --- |
| `hv say --session <uuid> "<text>" [--sticky \| --duration <ms>] [--position <anchor>]` | Show a standalone note (phase-level narration: "Reviewing your config files"). Default duration 8 s; `--sticky` keeps it until replaced or cleared (auto-clears after 10 idle minutes); `--duration` accepts 1000–60000 ms. Works in view-only DA sessions. |
| `hv say --session <uuid> --clear` | Remove the current message, sticky or timed. Idempotent. |

Action commands (`input`, `exec`, `spawn`, `clipboard set`, `file` writes,
`window` control, `desktop` auth, `support release-control`) take
`--say "<text>"` to bind the caption to the action itself — it is on screen no
later than the action lands, and the text is journaled on the action's log row.
`--say-sticky` makes that caption stick; `--say-position` hints an anchor
(`top-left|top-center|top-right|bottom-left|bottom-center|bottom-right`) — a
user drag beats hints for the rest of the session. Text is plain, max 200
characters, present tense, addressed to the person.

The bar is left out of `hv screenshot` output by default (any platform);
`--include-narration` keeps it in the image (server 4.3.28.0+, older systems
exit 78). It does appear in `hv ui tree` as a panel named "HyperView
Assistant" — ignore it.

## Apps (application discovery)

| Command | Purpose |
| --- | --- |
| `hv apps list --session <uuid> [--filter <substr>] [--category <name>] [--include-hidden]` | Enumerate the user-launchable applications on the system, each with a ready-to-use launch command. |

The source is the OS **launcher registry** (freedesktop `.desktop` entries on
Linux; Start Menu shortcuts, App Paths registry, and AppX packages on Windows),
not the package manager — LibreOffice appears as its handful of launcher
entries (Writer, Draw, …), never as 20+ package components. The scan runs
fresh on every call.

Every entry carries `launch.spawn_argv`, usable **verbatim** in program mode —
the standard "user wants an app but named no binary" flow is two calls:

```sh
hv apps list --session <uuid> --filter draw --json     # -> "spawn_argv": ["/usr/bin/libreoffice", "--draw"]
hv spawn --session <uuid> --program -- /usr/bin/libreoffice --draw
```

- `--filter` — case-insensitive **substring** match on the app name and the
  launch program's basename.
- `--category` — case-insensitive **exact** match on a freedesktop category
  (`Graphics`, `Office`, …). Only Linux desktop entries carry categories.
- `--include-hidden` — include `NoDisplay`/`Hidden` desktop entries (Linux only).

Caveats: listed ≠ launchable (licensing/GPU/display constraints may still
block); absence from the list is a strong signal the app is not installed.
Spawning a Windows `appx` entry (`explorer.exe shell:AppsFolder\<AUMID>`)
returns the *launcher's* pid, not the app's — verify with `hv window list`
instead of `hv process get`. On 4.3.27.0+ an `hv spawn --session <uuid> --program` launch also
answers `window_id`/`focused` with the window already in front; wait for
readiness with `--wait window:`. Requires the `system.apps` capability.

## Files

| Command | Purpose |
| --- | --- |
| `hv file put --session <uuid> <local> <remote>` | Upload a file. |
| `hv file get --session <uuid> <remote>` | Download a file. |
| `hv file list --session <uuid> <remote-path>` | List a directory. |
| `hv file stat --session <uuid> <remote-path>` | Stat a path. |
| `hv file copy --session <uuid> <src> <dst>` / `move <src> <dst>` | Copy / move on the remote. |
| `hv file delete --session <uuid> <remote>` / `mkdir <remote>` / `append <remote>` | Delete, create dir, append. |

## Inspect

| Command | Purpose |
| --- | --- |
| `hv process list --session <uuid>` / `hv process get --session <uuid> <pid>` | List or inspect processes. |
| `hv window list --session <uuid>` / `get <id>` / `focus <id>` / `move <id>` / `resize <id>` / `minimize <id>` / `maximize <id>` / `restore <id>` / `close <id>` | Inspect/manage windows. On 4.3.28.0+ `dialog: true` marks system and app modal dialogs (macOS permission prompt: `UserNotificationCenter`; Gatekeeper: `CoreServicesUIAgent`). |
| `hv clipboard get --session <uuid>` / `set` | Read/write the remote clipboard. |
| `hv capabilities list` / `hv capabilities check --session <uuid>` | The bundled catalog / what's actually granted on the session (three states: `granted`, `approval_required`, `denied`). |

## Approvals

Relevant when the key's capability policy sets a *granted* capability to
Guardian or Human approval: it needs a yes from the account's guardian or a
person — once per exact call, or once for every call until a capability grant
expires.
A blocked tool call exits **9**. Grants belong to (API key, system), not to a
session, so they outlive one. Full guidance: `hv guide approvals`.

| Command | Purpose |
| --- | --- |
| `<blocked command> --request-approval [--approval-reason TEXT]` | **Preferred.** On `hv exec` / `spawn` / `file` writes / `clipboard set` / `desktop` auth: attempt the call, and if the gate blocks it, ask for approval of *that exact call* (the account's guardian or a person decides). Still exits 9 (the call did not run); re-run the same command once approved. Inert when the call is allowed. |
| `hv approvals request <capability>… (--system NAME\|UUID \| --session <uuid>) [--reason TEXT] [--intent TEXT] [--wait]` | Blanket ask: every call of those capabilities on that system. Also how you request `session.open`. One open request per (key, system) — batch them. Name the system with `--system`, or pass `--session` to use that session's system; with neither it exits 4, and `--system` wins when both are given. |
| `hv approvals wait <approval-uuid> [--timeout 15m]` | Block until decided. Exit 0 approved, 3 denied/revoked, 1 expired or local timeout (the request stays open). On approval it says what was granted: one use of this exact call, this exact call, or all calls of the capability. |
| `hv approvals status <approval-uuid>` | Non-blocking read; exits 0 whatever the verdict. Shows the exact call a bound grant covers. |
| `hv approvals list --session <uuid>` | This key's open requests and live grants on the session's system, marked `[exact call]` or `[capability-wide]`, with time remaining. |

## Desktop (interactive remote session)

| Command | Purpose |
| --- | --- |
| `hv desktop login --session <uuid> --username <u> --password-stdin [--domain …] [--force]` | Log a user into the remote interactive session from the login screen (a same-user login also unlocks, kept for back-compat). `user_session_active`: that user already has a desktop session; none was started. `--force` (Linux only) logs out another user who is logged in, then logs in; it can take about 45 s. |
| `hv desktop logout --session <uuid> [--force]` | Log the current user out of the remote session. |
| `hv desktop lock` | Lock the remote interactive session. |
| `hv desktop unlock --session <uuid> --password-stdin` | Validate the password and clear the lock for the **currently logged-in** user. No `--username` — it never switches users or starts a session. `no_change=true` when not locked; fails when nobody is logged in. |

This is **not** `hv auth login` — `hv desktop login` drives the remote machine's
desktop session, while `hv auth` logs the CLI in to the console.

## Discovery

| Command | Purpose |
| --- | --- |
| `hv guide [topic]` | AI-oriented guidance for a topic. |
| `hv examples [command]` | Curated, runnable examples. |
| `hv <command> --help` | Flags and usage for any command. |
| `hv skill status [--all] [--check]` | Does this installed skill folder match the skill built into this hv? `--check` exits 1 when one is out of date. |
| `hv skill update [--all] [--yes]` | Rewrite out-of-date skill folders from this hv; `--all` covers every project `hv skill install` wrote to. |

The skill ships inside the hv binary: `hv skill install|status|update` work
offline and always write the docs for the hv you are running. `hv session start`
rewrites the nearest hv-installed skill folder of each client (Claude Code: the
project's `.claude/skills/`, else `~/.claude/skills/`; Codex and Antigravity CLI: the
project's `.agents/skills/`, else `~/.agents/skills/`) whenever it differs; the
next conversation reads it. `HV_SKILL_AUTOUPDATE=0` turns that off.

`hv session start` also asks the console, at most once a day, whether this hv is
current: a newer one prints one stderr line (run `hv upgrade`, then rerun); a
refused one exits 10 before anything else. `HV_VERSION_CHECK=0` turns the check
off.
