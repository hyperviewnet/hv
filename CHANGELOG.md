# Changelog

## v0.7.16

- **The MCP tool `apps_list` no longer points to `spawn_program`**, which the core tool set and the console's hosted MCP do not offer: it now says to quote an app's `launch.spawn_argv` into one `spawn` command (a macOS `.app` path: `open "<path>"`), and `spawn_program` says it takes a `launch.spawn_argv` as is. An `approvals_request` refused with `ERR_APPROVAL_NOT_REQUIRED` now ends with the next step (no approval is needed; make the call), from `hv mcp serve` and as `next` from the hosted MCP alike.

## v0.7.15

- **The texts hv gives an AI assume every call is allowed, and a refusal says what to do next.** The console's policy decides what needs permission, so no tool description, skill, guide topic, help text or printed hint tells the AI any more to check its capabilities first, to ask for an approval in advance or to plan around one; ChatGPT's safety check read the old wording as instructions to itself and stopped a chat. Instead, an `ERR_AUTOMATION_APPROVAL_REQUIRED` or `ERR_AUTOMATION_CAPABILITY_DENIED` tool error now ends with the next step, from `hv mcp serve` and as `next` from the console's hosted MCP alike, and `session_ensure` blocked by `session.open` answers the same way instead of with `hv` command syntax. New descriptions for the MCP tools `session_ensure`, `session_end`, `capabilities_check` and `approvals_request` (which loses its example). `hv capabilities check` and `hv inspect` no longer print a `Request with: hv approvals request` hint, a reused session's stderr note says it keeps working for a new task, and the exit-9 message adds: if the session was opened for another task, start it again with `--new` before requesting, since the approver reads the session's task. What the commands and tools do is unchanged.

## v0.7.14

- **New MCP tool `screen_show` (core)** shows the person the remote screen in the chat, in apps that support MCP Apps (a page the app draws inline); the assistant gets the same picture. `screenshot` stays the tool for the assistant's own look. From `hv mcp serve` and the console's hosted MCP alike; `core` is now 29 tools.
- **The MCP tools `session_ensure` and `session_end` now say to keep using the open session** when the task has changed, and to end it and open a new one only before asking for an approval. An idle session ends by itself. `hv session start --new` is unchanged.

## v0.7.13

- **New MCP tool `session_end` (core)** ends a session, as `hv session end` does, for every agent on the key. Call it when the work is done, or when the task has changed. From `hv mcp serve` and the console's hosted MCP alike; `core` is now 28 tools.
- **The MCP tool `session_ensure` no longer takes `new`.** It only opens or reuses a session. When it answers `task_differs: true`, call `session_end`, then `session_ensure` with the new task. `hv session start --new` is unchanged.
- **The MCP tools `input_type`, `input_key` and `input_key_down` no longer take `allow_secure`.** A focused password field refuses typing, and the error now tells the assistant to ask the person to type it. `hv input --allow-secure` is unchanged.

## v0.7.12

- **`hv mcp install --client=cline` calls the client "Cline"**, no longer "Cline (VS Code)": the settings file it writes is shared by Cline's IDE extension and its CLI.
- **The MCP tools' hints now say what a tool can really do.** Clicking, typing, pressing or holding a key, holding or releasing a mouse button, dragging, setting the clipboard and copying a file are marked destructive, because a click can press Delete or Send and a copy can overwrite a file. The tools that run commands or programs, click, type, press or hold keys, use mouse buttons or drag are marked open-world, because they can reach anything the remote computer can. An app that asks before destructive tools, such as Codex, may now ask before each click or key press. What the tools do is unchanged.
- **`hv desktop login --force`** logs out another user who is logged in, then logs in (Linux only; Windows and macOS are unchanged). Viewers of that user's session are asked first, so the call can take about 45 s, and hv waits up to 90 s for it. `--dry-run` and `--request-approval` carry the flag, and `hv approvals` shows a `Force:` line for a forced login or logout. The MCP tool `desktop_login` takes `force` (default false) and is now marked destructive.

## v0.7.11

- **Every MCP tool has a title**, a short display name such as "Take a screenshot" for `screenshot` or "Run a command" for `exec`, sent both as the tool's `title` and as `annotations.title`, from `hv mcp serve` and the console's hosted MCP alike. The Claude directory requires one on every tool. Tool names, descriptions, arguments and the read-only, destructive, idempotent and open-world hints are unchanged.
- **`hv mcp install --client=cline` writes `~/.cline/data/settings/cline_mcp_settings.json` on every system**, the file Cline's IDE extension and its CLI now share. It wrote the VS Code extension's old Linux location before, and on macOS and Windows you had to use `--print` and add the entry yourself. An entry left in the old file is not moved: run the install again, and remove the old entry by hand if you like.

## v0.7.10

- The checksums of the MCP bundles in the MCP Registry match the downloads again. In 0.7.9 they did not, so an app that checks them refused to install hv from the registry.

## v0.7.9

- **The MCP tool `systems_find` lists every system the key reaches when called without `name_or_uuid`** (or with `""`), so an assistant can answer "which computers can I use?". It returns `{"systems": [...], "total": N, "truncated": bool}`, online systems first, then by host name, at most 50 rows; `folder_uuid` and `online_only` still filter. A key that reaches nothing gets an empty list and a hint, not an error. A name that matches several systems returns `candidates` in the same order and with the same 50-row limit, plus `total` and `truncated`. A uuid, a single match and a name with no match work as before. The console's hosted MCP endpoint behaves the same.

## v0.7.8

- **The public repo is a HyperView plugin** for Claude Code, Codex and Antigravity CLI (and carries a Cursor manifest, not listed yet): the hyperview skill plus the console's hosted MCP server `https://console.hyperview.net/api/mcp`, which you sign in to with OAuth. It does not install `hv`. If `hv` is already installed and signed in, the agent uses that instead. Claude Code: `/plugin install hyperview --marketplace hyperviewnet/hv` (2.1.275+; older: `claude plugin marketplace add hyperviewnet/hv`, then `claude plugin install hyperview@hyperview`), then sign in from `/mcp`. Codex: `codex plugin marketplace add hyperviewnet/hv`, `codex plugin add hyperview@hyperview`, `codex mcp login hyperview`. Antigravity CLI: `agy plugin install https://github.com/hyperviewnet/hv`, then `/plugin` > hyperview > Sign in. A client that also has an `hv mcp install` entry shows two sets of HyperView tools; keep one.
- **The hyperview skill works with the HyperView MCP tools as well as with `hv`.** A new section at the top says which to use: `hv` when it is installed; otherwise the HyperView tools, with a map from commands and flags to tool names and arguments (`hv session start` → `session_ensure`, `--wait` → `wait`); never both in one task. SKILL.md is shorter, so Antigravity CLI reads all of it: held input, on-screen narration, Windows 4.3.21.0 menus and dialogs, and working without the accessibility tree moved to the new `references/gui.md`, with a link where each was.
- **README fix:** "The first five minutes" now opens the session with `--task` and passes its uuid (`--session current` does not exist), and the first screenshot in the README and `docs/quickstart.md` no longer passes `--display 0`.

## v0.7.7

- **The console's hosted MCP endpoint has one address.** `hv guide mcp`
  and `docs/mcp.md` now point Claude.ai, Gemini and ChatGPT at
  `https://console.hyperview.net/api/mcp` (the console's address followed
  by `/api/mcp`) instead of a per-key MCP URL: add it as a custom
  connector, sign in, and on the approval page choose a connector key or
  let the console create one.

## v0.7.6

- **Breaking: MCP tool names use `_` in place of `.`** (`systems.find` is now `systems_find`, `session.ensure` is `session_ensure`, `ui.get_text` is `ui_get_text`, `input.mouse_down` is `input_mouse_down`), in every toolset, for every client, from `hv mcp serve` and the console's hosted MCP alike. Names without a dot (`exec`, `screenshot`, `approvals_request`) are unchanged, and so are capability codes (`system.info`, `shell.exec`), subcommands and toolset names. Antigravity CLI drops every tool whose name has a dot. The old names are not accepted: allow-lists in an agent's settings that name the old tools need the new names, for example Claude Code rules `mcp__hyperview__systems.find` (now `mcp__hyperview__systems_find`) and Codex `[mcp_servers.hyperview.tools."systems.find"]` (now `[mcp_servers.hyperview.tools.systems_find]`).
- **`hv skill install --client=antigravity` replaces `--client=gemini`.** Google replaced Gemini CLI with Antigravity CLI (`agy`), which reads the same skill folders as Codex: `~/.agents/skills/<skill>/` (user scope, the default) or `.agents/skills/<skill>/` (`--scope project`), so the folder is unchanged. `--client=gemini` is gone and fails like any unknown client, and `GEMINI_CLI_HOME` is no longer read. Install and uninstall still remove the stub earlier hv versions wrote into `./GEMINI.md` and `~/.gemini/GEMINI.md`, which Antigravity CLI still reads. A headless run (`agy -p`) runs `hv` only when `"command(hv)"` is in `permissions.allow` in `~/.gemini/antigravity-cli/settings.json`.
- **`hv mcp install --client=antigravity` replaces `--client=gemini`.** It adds the `hyperview` entry (`command`, `args`) to the `mcpServers` object of `~/.gemini/config/mcp_config.json`, the one file Antigravity CLI reads MCP servers from, and creates the folder if needed; other servers and keys are kept. User scope only: `--scope project` is refused, since Antigravity CLI reads no project file. Antigravity CLI passes your shell environment to the server, so the install hint is the same as Cursor's. `--client=gemini` is gone, and nothing writes `~/.gemini/settings.json` any more. A headless run (`agy -p`) runs the tools only when `"mcp(hyperview/*)"` is in `permissions.allow` in `~/.gemini/antigravity-cli/settings.json`.
- **New MCP tool `ui_at_point` (core).** The element under a display-local point — the window there by z-order, then the element a click would land on — as `hv ui at-point --json` prints it; nothing under the point is a normal result ("no element at (x,y)"), accessibility unavailable is a tool error with the reason. It is the tool `input_click` and `input_drag` already named when the point at an element's centre belongs to another element. `core` is now 27 tools (the console's hosted MCP, 26).

## v0.7.5

- **`hv skill install --client=gemini` installs the skill folder** instead of a stub in `GEMINI.md`, into the folders Codex uses: `~/.agents/skills/<skill>/` (user scope, now the default for gemini; `$GEMINI_CLI_HOME/.agents/skills/` when `GEMINI_CLI_HOME` is set) or `.agents/skills/<skill>/` with `--scope project`, which Gemini CLI reads only when started in that directory, in a folder it trusts. Gemini CLI reads `~/.agents/skills/` as well as `~/.gemini/skills/` and warns at every start when one skill sits in both, so it shares Codex's copy rather than getting its own: one install serves both, installing for one over the other's copy re-tags it (one folder, one `skills.yaml` entry, one row in `hv skill status --all`, one refresh and note at `hv session start`), and uninstalling for either removes it for both. Install and uninstall remove the `<!-- BEGIN <skill>-cli -->` section earlier versions wrote into `./GEMINI.md` and `~/.gemini/GEMINI.md` (the rest of the file stays; `--print` lists it). Install prints how to check the skill (`gemini skills list`), that Gemini CLI asks before it loads the skill and runs hv (a headless `gemini -p` needs them allowed, for example `--approval-mode yolo`), and `hv mcp install --client=gemini`.
- **`hv mcp install --client=gemini`** adds the `hyperview` entry to the `mcpServers` object of `~/.gemini/settings.json` (`$GEMINI_CLI_HOME/.gemini/settings.json` when `GEMINI_CLI_HOME` is set), or `./.gemini/settings.json` with `--scope project`, the shape `gemini mcp add` writes. Every other setting and server in the file keeps its value, and a second install changes nothing; `hv mcp uninstall --client=gemini` removes only the hyperview entry. A settings file with comments is not plain JSON: the entry is printed, the file left alone, exit 1. Install prints how to check (`gemini mcp list`) and that Gemini CLI starts MCP servers only in a folder you have trusted (and, for `--scope project`, reads the file only when started in that directory). Gemini CLI does not pass `HV_API_KEY` from your shell to the server: sign in with `hv auth login`.
- **A reused session says when it has another task, and `hv session start --new` starts over.** A reused session keeps the task it was opened with, and reviewers judge your calls against that one. When the `--task` you gave differs, `hv session start` prints on stderr `Reusing the session opened for: "<stored task>". Reviewers judge your calls against that task. If your task has changed, run this command again with --new.`; `--json` (and the MCP `session.ensure` result) carries `task_differs`. `--new` (MCP: `new`) ends this key's open session on the system, for every agent using the key there, and opens one with the task given; the text output names the session it ended, `--json` has it as `replaced_session_uuid`. A start with `--new` whose answer is lost is reported as an unknown outcome (exit 11) rather than safe to repeat, since repeating it would end the session the first attempt opened.
- **`hv file get <remote> -o -` prints the file** instead of writing a local file named `-` (`-o stdout` does the same, as for `hv screenshot`), for files of any size; the chunked download no longer creates a temporary file beside `-`. `hv file get <remote> -` (or any second argument) is still refused, now with what to type instead: output goes to stdout by default, `--output <file>` saves it.
- **`hv session start` and `hv session get` show the policy buckets.** `--json` (and the MCP `session_ensure` result) adds `granted`, `approval_required` and `denied`, the lists and keys `hv capabilities check --json` reports for the same session; the session's `guardian_capabilities` passes through. In text mode both print a "Requires approval (n): [...]" line and a "Denied  (n): [...]" line in the `capabilities check` format, each only when its list is not empty (`session start` prints them after the Task line). `hv capabilities check`, MCP `capabilities_check`, both session commands and `session_ensure` now share one bucket helper.
- **Approvals say who reviews and who decided.** hv reads the console's `review_stage` (`GUARDIAN` or `HUMAN`) and `decided_by_kind` instead of assuming a person: a new request prints "The account's guardian is reviewing it" or "A person has been notified"; `hv approvals wait` and `request --wait` wait for "the guardian's decision" or "a person's decision", and print one line when the guardian passes a request to a person; outcomes say "Approved by the guardian", "Denied by a person" and so on (a revocation names nobody, and an expired request says to ask the person only when a person had it); a blocked call quoting a denied request says "the guardian denied it", "a person denied it" or "it was denied". `hv approvals status` adds `reviewer:` and `decided_by:` lines, and `--json` plus the MCP `approvals_request` / `approvals_status` results carry `review_stage` (and on status, `decided_by_kind`). A create or status response without a valid `review_stage` is now an error naming the field (exit 6). Help, guide, skill and MCP descriptions no longer say a human reviews every approval.

## v0.7.4

- **Codex sandbox advice that works on Codex CLI 0.175.0.** `hv skill install --client=codex` and the exit-7 message hv prints inside Codex's sandbox now give the rule `prefix_rule(pattern=["hv"], decision="allow")` for `~/.codex/rules/default.rules` (`$CODEX_HOME/rules/default.rules` when `CODEX_HOME` is set; create the file if it is missing), then a new Codex session, or `hv mcp install --client=codex`. The sandbox message tells Codex's model to use the hyperview MCP tools when its session has them, otherwise to ask the user for the rule. Dropped: "approve running hv outside the sandbox" (Codex's default session cannot ask) and `network_access = true` under `[sandbox_workspace_write]` (on its own it leaves the network off).

## v0.7.3

- **`hv skill install --client=codex` installs the skill folder**, the same bundle Claude Code gets, byte for byte, instead of a stub in `AGENTS.md`: `~/.agents/skills/<skill>/` (user scope, now the default for codex) or `.agents/skills/<skill>/` with `--scope project`, where Codex reads skills. It carries the `.hv-skill.json` marker and is recorded in `~/.config/hv/skills.yaml`, so `hv skill status|update` cover it. Install and uninstall remove the `<!-- BEGIN <skill>-cli -->` section earlier versions wrote into `./AGENTS.md` and `~/.codex/AGENTS.md` (the rest of the file stays; `--print` lists it). Install prints how to let hv reach the network from Codex's sandbox.
- **`hv session start` keeps every skill-folder client current**: it refreshes the nearest managed copy under `.claude/skills/` and under `.agents/skills/` (else the user-scope folder of each), so one session start can update both, with one note per refreshed folder naming its client.
- **`hv mcp install --client=codex`** adds a `[mcp_servers.hyperview]` table (command, args, and an `env` sub-table only for a non-default `HV_CONSOLE_URL`) to `~/.codex/config.toml`, `$CODEX_HOME/config.toml` when `CODEX_HOME` is set, or `./.codex/config.toml` with `--scope project`. Every other byte of the file stays; an existing hyperview table is replaced where it stands, so a second install changes nothing. A file that is not valid TOML, or a hyperview entry written as an inline table, with dotted keys or under a quoted header, falls back to printing the snippet. `hv mcp uninstall --client=codex` removes only those tables. The install/uninstall drift messages no longer say "JSON shape".
- **MCP server instructions open with a one-sentence summary** of what HyperView does (at most 250 characters, the part Codex shows its model), then a blank line, then the privilege model as before.

## v0.7.2
- **added DA support for Mac OS**. DA now correctly detects Mac OS.

## v0.7.1

- **`hv mcp serve` speaks MCP 2026-07-28** (mcp-go v1.6.0): the stateless revision, with no handshake — a client sends its protocol version, capabilities and optional clientInfo in each request's `_meta` and gets the server's instructions from `server/discover`. Clients that send `initialize` keep working as before.
- **X-HV-Client under a 2026-07-28 client** takes the client name from the tool call's own clientInfo (`mcp` when that request carries none), never from an earlier request; legacy clients still name themselves once, at `initialize`.
- **`hv mcp serve` help: shutdown.** When stdin closes, or on SIGINT/SIGTERM, in-flight tool calls are cancelled and answered with an error result before the process exits (0 on end of input, 1 on a signal). The help used to say they were allowed to finish.

## v0.7.0

- **GNOME Wayland (server builds after 4.3.48.0).** `hv system-info` and `hv inspect` show `Display server:`, `Active window: none (<reason>)`, `Open windows: none (<reason>)` and a display's backing scale where it differs from its scale; `--json` carries `display_server`, `active_window_reason`, `open_windows_reason`, `displays[].backing_scale` and `displays[].logical_width`/`logical_height`.
- **Remedies for the new reasons**, after the server's message and `[reason=…]`, exit codes unchanged: `gnome_extension_unavailable` (any error, and the `hv ui` / MCP `ui.get_text` empty answers) says the system's user must log out and in again; `session_locked` on `ERR_AUTOMATION_NO_ACTIVE_DISPLAY` and `ERR_AUTOMATION_INPUT_UNAVAILABLE` says to run `hv desktop unlock`, then retry (a screenshot up to 10 s later); `character_not_typable` names the character and index from which the text was not typed; `input_display_unavailable` says the headless session's display could not be loaded; `ERR_AUTOMATION_INPUT_NOT_ACTIVE` with `actual_pid` 0 says no application window holds the keyboard, and with `shell_has_keyboard` that a GNOME Shell surface has it; `ERR_AUTOMATION_WINDOW_ON_OTHER_SPACE` (and `window_on_other_space`) says to `hv window focus` the window first; `user_session_active` says that user already has a desktop session. `ERR_AUTOMATION_NO_ACTIVE_DISPLAY` now keeps the server's message and reason.
- **Docs, guide, skill and MCP instructions:** at a lock screen, screenshot and input answer 409 `session_locked` on GNOME Wayland while the HyperView extension is not running; the window list and `--if-active-pid` need the extension there; GNOME's top bar and menus are in the UI tree as app `gnome-shell`.

## v0.6.9

- **Breaking: every command names its session.** A command that targets a session needs `--session <uuid>`; without it, it exits 4 with `--session <uuid> is required: every command names the session it targets. 'hv session start <system>' prints the uuid, and returns the already-open session when this key has one on that system.` `hv session start` and `hv support wait --start-session` no longer pin the session: they print its uuid (`Pass --session <uuid> on every command for this system.`), `--json` unchanged. `hv session use` is gone, and `state.yaml`'s `current_session` is no longer read (an old file still loads; the next save drops the key). Why: every hv on a workstation shared that one pointer, so two agents driving two systems sent commands to each other's system. `hv inspect <system>` without `--session` still uses a temporary session; `hv session actions` takes the uuid argument or `--session`; `hv approvals request` takes `--system` or `--session` (exit 4 with neither). Every example in `--help`, `hv guide`, `hv examples` and the public docs now carries `--session <uuid>`, and every `hv session start` example carries `--task`; the hints in error messages and command output name the session too (the uuid itself where hv has it). `hv dev check-argv` reports a missing `--session` as `missing_required`.
- **Fix: an unknown subcommand under a group fails.** `hv session use <uuid>` and `hv window frobnicate` used to print the group's help and exit 0; they now exit 1 with `unknown command "use" for "hv session"` (and a suggestion for a near miss), the same message and `--json` envelope as an unknown command at the root. `hv <group>` with no arguments still prints its help and exits 0. Its help now shows a `hv <group> [flags]` usage line.

## v0.6.8

- **Docs, guide, skill and MCP text for the privilege/elevation model:** new `hv guide admin` topic. `hv exec` and `hv spawn` run as the logged-in user, not elevated (on Windows the UAC-filtered token, even for an Administrators member). `hv screenshot` and `hv input` reach the UAC Secure Desktop and the login/lock screen. To elevate on Windows, launch with RunAs and click the UAC dialog's Yes through hv. A `locked` frame showing that dialog is a consent prompt, not a lock. The `session_state=locked` note on stderr now says so. The "no interactive user session" error says screenshot and input still work, and `hv system-info` shows an admin user as `(admin; exec runs non-elevated)`. The MCP server sends the model as its initialize instructions. No behavior change.

## v0.6.7

- **Exit 11: the outcome is unknown.** The console's 504 `ERR_AUTOMATION_OUTCOME_UNKNOWN` (an action was sent and no answer came back) exits 11 with `No answer came back from the system. The action may or may not have run. Check the system's state before repeating it.`; `--json` keeps the code and `details.dispatched`. hv's own deadline, or a dropped connection after an action was sent, exits 11 the same way (it was exit 7 "context deadline exceeded"). A read that loses its answer stays exit 7 and says `timed out after N s; nothing was changed, safe to repeat`. The MCP tools report the same.
- **`ERR_AUTOMATION_SYSTEM_UNREACHABLE`** exits 6 with `The system is unreachable. Nothing was run; it is safe to try again.` on a read, a session start/end, or when the console sends `context.dispatched: false`; on any other action (a console without the outcome contract, which sends this code for a lost answer) it exits 11 with the unknown-outcome line and `details.dispatched: "unknown"`, and the MCP tools return `ERR_AUTOMATION_OUTCOME_UNKNOWN`. **`ERR_AUTOMATION_VENUE_PAYLOAD_TOO_LARGE`** exits 1 with its own line instead of the 10 MiB file-cap message.
- **Longer deadlines.** The default per-call deadline is 60s (was 30s), a screenshot gets 120s, and `hv input type` (and the MCP tool) adds `delay_ms × (characters − 1)`, as the console does.
- **Reads are retried; actions never are.** Read-only POSTs (screenshot, system-info, window/process lists, ui, file get/stat/list, clipboard get, apps, wait) and session start/end are retried on a transport error or a 5xx without the console's JSON error envelope, never on an envelope (the console already retried). No action is re-sent once it may have reached the console.

## v0.6.6

- **`hv window close` says whether the window went (server 4.3.38.0+).** The answer's `closed` prints `close: window N closed.`, or `still open` naming the window and the one that took focus (`foreground`, likely a save prompt). `--json` and the MCP `window.close` tool carry `closed` and `foreground` as received; an older server sends neither and the 0.6.3 "requested … confirm with --wait gone:window" line stays.
- **A frozen app is named.** 409 `ERR_AUTOMATION_APP_NOT_RESPONDING` exits 1 with `<process> is not responding (window "<title>") — wait, or close it; the other windows still answer`; the context rides `--json` details.
- **The secure-input refusal names the keys that pass.** `reason: focus_unknown` (focus could not be read: a frozen app, a browser tree not built yet) says so; `secure_input` (or no reason, older servers) keeps the field line and adds that Tab, Shift+Tab, Escape, Return, arrows and chords still go through.
- **Exec timeouts name the exec.** The exit-124 line (CLI and MCP) ends with `(exec_id <id>)` when the 504 carries one; `--until-success` names it in its give-up line.
- **`hv system-info` keeps the `accessibility` block** in `--json` and the MCP tool; text mode prints `ui: unavailable (<reason>)` when it is unavailable.
- **Docs, guide, skill and MCP text for server 4.3.38.0:** `--key A` is Shift+a and punctuation goes by name (`slash`, `period`, `plus`, …); Windows exec runs `cmd.exe /S /C "<line>"`, so quotes survive without `--shell powershell`; on a password field only keys that type are refused (Tab, Escape, Return, arrows, chords pass), and the 409 carries `context.reason`; `--wait-max-depth` defaults to 25 (8 before 4.3.38.0); `hidden_reason` may be `not_responding`. The retired 4.3.35.0 workarounds (Unicode injection on Windows, `--key A` types "a", press Return with `--allow-secure`, only a mouse click moves focus out) are gone.

## v0.6.5

- **Off-screen elements are listed, not lost (server 4.3.37.0+).** `hv ui find` and `hv ui tree` print the elements the server left out for not being on screen under a `HIDDEN (n)` section with a `REASON` column (`not_showing`, `zero_area`, `zero_area_ancestor`, `sentinel_bounds`, `lower_tier`; an unknown reason prints as sent); a result without any reads as before. `--include-hidden` puts them back in the main list. `--json` carries `hidden` and `window_scope` as received (output schema stays 1).
- **`hv ui find --window` says when it widened.** When no frame matched the window and the server searched the whole application (`window_scope: application`), a one-line note says so.
- **By-name clicks and drags explain a miss.** `hv input click --element` and `hv input drag --from-element/--to-element` still never target a hidden element, but when nothing visible matches, the exit-5 message names up to ten hidden candidates (`role:name (reason)`) and `details.hidden` lists them; the MCP `input.click`/`input.drag` tools name them the same way.
- **MCP `ui.find` and `ui.tree` take `include_hidden`** (boolean, default false) and return `hidden` / `window_scope` as the server sends them.

## v0.6.4

- **Docs and skill, from a Windows run on server 4.3.35.0:** `--app` matches the process or executable name, not the window title, and on Windows searches only the app's first top-level window; a focused password field refuses every key, so only a mouse click moves focus out (with the fill recipe); browser pages need `--wait-max-depth 25`, and browser chrome repeats names (give `--role` and `--window`); Windows `hv exec` defaults to cmd, which mangles quotes (use `--shell powershell`), and `timeout /t` exits 1 (use `Start-Sleep` or `ping -n`); click a late-focusing flyout (Search, Start) with `--wait stable` before typing; in `hv guide actions`, Windows injects `type` and unmodified symbol keys as Unicode (a remote-desktop viewer, VM console or game misses them), `--key A` types "a", and symbol keys take the literal character (`--key plus` for +).

## v0.6.3

- **`hv file get --json` honours `-o`.** The file is written first in every mode; `--json` with `-o` then prints the read's metadata without `content`, plus `output` (the local path) and `bytes_written`. Without `-o`, `--json` still embeds the content.
- **`hv file list` of a Windows path from a Linux client shows bare names** (`atom`, not `../C:\Users\atom`): the listed directory is stripped as text, and an entry outside it shows its name.
- **`hv window close` no longer says "OK."** The server only posts the close request, so the text output says the close was requested and how to confirm it (`--wait gone:window:<title>` or `hv window list`); `--json` and the other controls are unchanged.
- **By-name clicks and drags check the screen first.** `hv input click --element` and `hv input drag --from-element/--to-element` (and the MCP `input.click`/`input.drag` tools) now hit-test each element's centre (`element_at_point`) before the mouse moves, and refuse with exit 5 (`details.reason: hit_test_mismatch`, both elements named) when a different control or a container is there, or nothing is — some apps report bounds off from where they draw (LibreOffice Writer's toolbar sits 25 px high, so clicking Open hit the Edit menu). A child of the target under the point, or the same id or role+name+bounds, passes; a target with no readable tree proceeds. `--no-hit-test` (CLI only) clicks the reported centre anyway; `--json` reports `hit_test: verified | skipped: <reason>`.
- **`hv ui at-point --display D --x X --y Y`** shows the element under a point, with its window, app and path.
- **An ambiguous `--element` name lists its candidates** (up to 10: role, name, bounds, display, path tail) in the error and in `details.candidates`, in both the CLI and the MCP tools.
- **`--app` help says what it matches:** a case-insensitive substring of the process or executable name (`msedge`, `soffice`), not the window title, and on Windows only the app's first top-level window is searched (pass `--window <id>` for another) — on `hv ui find|tree`, `hv input click|drag`, `hv guide`, the skill's command reference and the MCP `app` parameters.

## v0.6.2

- **Breaking: a session needs a task.** The console now refuses a session
  create without a non-empty `task` (400 `ERR_AUTOMATION_SESSION_TASK_REQUIRED`).
  `hv session start` requires `--task "<what you are here to do>"` (one line,
  max 500 chars) and exits 1 before anything is sent, `--dry-run` included,
  when it is missing or blank; the MCP `session.ensure` tool lists `task` as
  required and refuses a missing or blank one as a tool error. `hv inspect` and
  the MCP `inspect` tool open their probe session with
  `hv inspect: read-only probe of <system>`, and `hv support wait
  --start-session` takes an optional `--task` (default `Support session for
  <system> via support link <link uuid>`). An older hv's `hv inspect`, MCP
  `inspect` tool and `hv support wait --start-session` cannot send a task and
  fail against this console: upgrade.
- **The hyperview skill teaches act-and-verify, not screenshot-act-screenshot.**
  SKILL.md's core loop is now: know the state (`hv window list`,
  `hv ui get-text --focused`, `--if-active-pid`), act with `--wait` on a
  predicate that means done and `--observe` for the data you would check, read
  the result from that call's JSON. When the observation answers the question,
  no screenshot follows. `hv exec`/`hv spawn` material moves to its own section,
  `templates/screenshot-and-click.sh` is replaced by `templates/act-and-verify.sh`,
  and `references/commands.md` and `hv guide wait` state the same rule.
  Installed skill folders are rewritten at their next session start.

## v0.6.1

- **A command that outlives its timeout exits 124.** New exit code 124
  (GNU `timeout`'s) for an exec that ran past its timeout, whichever way
  the server reports it: the new 504 `ERR_AUTOMATION_EXEC_TIMEOUT`, which
  used to print `ERR_AUTOMATION_BAD_REQUEST: could not run the command
  (HTTP 400)`, or a 200 with `timed_out: true`, which used to exit 255
  (the remote -1). Both print `hv exec: remote command timed out; it may
  still be running on the system` (plus the server's detail, if any);
  stdout/stderr and the `--json` result are unchanged. The MCP `exec`,
  `exec.script` and `exec.program` tools return that same line as a tool
  error, prefixed `ERR_AUTOMATION_EXEC_TIMEOUT:`.
- **Command mode refuses a join that would lose your quoting.** `hv exec`
  and `hv spawn` join the args after `--` with spaces, so
  `hv exec -- bash -c 'a && b'` reached the remote shell as
  `bash -c a && b` and silently ran something else. More than one arg with
  whitespace inside one of them now exits 1 before anything is sent, naming
  the argument: quote the whole line as one argument
  (`hv exec -- 'bash -c "a && b"'`) or use `--program`. `-- ls -la /tmp`
  and `--program` are unaffected.
- **`hv exec --until-success [--poll 5s] [--for 10m]`** re-runs the same
  exec until it exits 0, pausing `--poll` between attempts. On success it
  prints that attempt's output and exits 0; when `--for` runs out it prints
  the last attempt's output and `hv exec: command still failing after <for>
  (<n> attempts, last exit <code>)`, exit 124. A timed-out attempt counts
  as a failed one; any other error, or an OS dialog, ends the loop.
  `--timeout` still bounds each attempt, `--wait`/`--observe` are refused
  with it, and `--json` prints `{attempts, succeeded, result}`. Each
  attempt carries `X-HV-Poll-Attempt: <n>`, which the console records on
  the action log. Not in MCP: it would be a new handler loop, not a schema
  line.
- **The exec budget is documented,** with the pattern for longer jobs: a
  command gets 30 s, `--timeout` up to 300, then exit 124. For longer,
  `hv spawn` the job writing its output and a final `echo EXIT=$?` to a
  file, then `hv exec --until-success -- 'grep -q ^EXIT= <file>'` and read
  the file. In `hv exec --help`, `hv guide actions`, `hv examples exec`, the
  MCP `exec` description and its `timeout_secs`, and the skill.
- **Skill:** new blocks in the `hyperview` SKILL.md for long-running
  commands, typing into search/autocomplete boxes (`--delay-ms 30 --wait
  text:"…"`), privileges (exec is not elevated; `--stdin "$PW" --
  'sudo -S <cmd>'` every time, since each exec is a fresh process with no
  tty), and what `window:` matches (title or process basename,
  case-insensitive substring). Every installed skill folder is rewritten at
  its next session start.
- **`hv session actions` has a RESULT column** after OUTCOME, from the
  console's new `result` field: OUTCOME `ok` only means the call was
  delivered, so an exec that exited 1 now reads `exit 1` there. Blank from
  a console that does not send it; `--json` passes the field through.
- Exit 124 is listed in `hv --help`, `hv guide output` and the generated
  docs.

## v0.6.0

- **Support links print and return `connect_url`; `agent_url` now points at
  the console's Remote support page.** While a link is `SHARING`,
  `hv support create|status|wait` show `connect_url` — a secret browser link
  to the person's session — and `--json` carries it (null otherwise).

## v0.5.9

- **`hv provision keys` lists in-scope keys only; `--all` adds the rest.**
  The default list now holds just the keys whose systems this API key
  could reach, so every IN SCOPE cell reads `yes`; `--all` also lists the
  out-of-scope ones (`include=all`). `hv provision install-command`
  without `--key` picks from in-scope keys only, so an out-of-scope key
  beside the one in-scope key no longer stops it with exit 1. `--key`
  still takes an out-of-scope key by name or uuid and warns on stderr.
  When no key is in scope but some are reachable, both exit 5 with a
  message that counts them and points at `hv provision keys --all`; with
  nothing reachable the old message stands. A `--key` that matches
  nothing now points at `hv provision keys --all`.

## v0.5.8

- **`hv systems wait --token` stops early when installs fail.** Each poll
  also reads the token's install reports (server 4.3.32.0+); once failed
  runs plus systems found reach the token's installs, the wait exits 1 at
  once with `install failed at <step>: <reason> (<host>, <when>)` per run
  and the install log paths, instead of running out the timeout. A failure
  on a host whose system registered later does not count. `--json` puts
  `install_reports` (and `systems`) in the error details. A timeout lists
  the runs that never registered, and every timeout message names
  `/var/log/hyperview-install.log` and
  `C:\ProgramData\ReadyTech\HyperView\install.log`.
- **`hv provision installs (--key <name|uuid> | --token <uuid>)`** lists
  installer runs, newest first: `WHEN HOST STATUS STEP REASON TOKEN
  SYSTEM`, `--limit` 1–200, `--json`. An unknown key exits 5, a shared name
  1, a key kept off automation 3.
- **LAST INSTALL column** in `hv provision keys` (before UUID) and `hv
  provision tokens` (before SYSTEMS): `failed packages 3m ago`,
  `registered 2h ago`, `started 1m ago` or `-`. `--json` carries
  `last_install`.
- **FQDN.** `hv systems get` (and `wait`) prints `FQDN:` after `Host:`
  when the server reported one; `--json` carries `fqdn`. `--host` matches
  the host name or the FQDN exactly, `--name` takes an FQDN substring.
- **Guide and skill:** `hv guide provision` covers the early stop, `hv
  provision installs` and the log paths; the provisioning reference adds
  the 4.3.32.0 headless session (window manager and accessibility bus, so
  `hv ui tree/find` work), `QT_XCB_NO_XI2=1` for Qt apps that ignore
  input, UAC through hv for elevated installs on Windows, `hv window
  close` for what `hv spawn` started, and that a cloud VM's key must not
  use the HARDWARE video driver mode.

## v0.5.6

- **`hv mcp serve` offers the `core` toolset by default.** The server
  starts with the 26 tools a task normally needs instead of every set;
  `--toolsets all` restores the old list. A client config written by
  `hv mcp install` without `--toolsets` gets `core` on its next launch.
- **MCP tools carry annotations.** Every tool has read-only, destructive
  and idempotent hints, so clients that gate approvals on them (Claude.ai,
  Claude Desktop) can auto-approve the 13 read-only core tools.
- **Cloud assistants connect without hv.** `hv guide mcp` and
  `docs/mcp.md` point Claude.ai, Gemini and ChatGPT at the console's
  Connector API keys: the console hosts the core tools behind an OAuth
  MCP endpoint.

## v0.5.5

- **`hv provision keys --json` no longer reports `target_version_string`.**
  It has been `null` on every key since the console dropped the
  installation-key version pin: every key installs the recommended build.

## v0.5.4

- **`hv provision install-command`: `--desktop-user` /
  `--desktop-password-stdin` are renamed `--os-user` /
  `--os-password-stdin`**, and `--json` reports `os_user` instead of
  `desktop_user`. The flags create an OS user on the VM for
  `hv desktop login`, which any system you exec on needs, not only desktop
  ones. The old names are removed (no alias): they are now unknown flags.
  Behaviour, validation and the cloud-init output are unchanged.

## v0.5.2

- **Headless cloud VMs work out of the box with `--format cloud-init`.**
  The `#cloud-config` block now sets `package_update: true` above
  `runcmd`: the server installer apt-installs X and audio packages, which
  failed on a stock cloud image until the package index was refreshed.
- **`hv provision install-command --desktop-user <name>
  --desktop-password-stdin`** (cloud-init only) adds a `users:` entry
  (`lock_passwd: false`, `/bin/bash`, the image's default user kept) and a
  `chpasswd` block with the password read from stdin, so a headless system
  has a user for `hv desktop login` — without a desktop session,
  screenshots and exec are refused. The two flags go together; a user name
  must be a valid Linux name and the password one line. A stderr line says
  to run `hv desktop login --username <name> --password-stdin` once the
  system is online; `--json` adds `desktop_user`. The password is stored in
  the VM's user-data in plain text, like the token.
- **Docs:** a "Headless cloud VMs" section in `hv guide provision`, the
  skill bundle (`references/provisioning.md`, SKILL.md,
  `references/commands.md`) and a `hv examples provision` entry: package
  index, `hv desktop login`, and FQDN host names (wait by `--token` or
  `--ip`). `hv systems wait --help` says cloud hosts report an FQDN that
  `--host <instance>` does not match; matching is unchanged.

## v0.5.1

- **`hv provision install-command` mints a provisioning token.** It now
  calls `POST /api/automation/installation-keys/{key}/provisioning-token`
  and prints the token's install command/URL instead of the key's
  permanent one. Every run mints a new token, valid for `--ttl` (default
  `1h`, `5m`–`720h`) and `--installs` systems (default 1, 1–500); `--label`
  names it. `--ephemeral <duration>` (`5m`–`720h`) has the console retire
  the token's systems once they have been offline that long. One stderr
  line names the token and its limits (not with `--json`); `--json` data is
  the mint response (`token`, `installation_key`, `in_scope`, `commands`,
  `urls`) plus `selected_os` and `text`. `--dry-run` prints the POST and
  its body. stdout is still only the requested text. The macOS/Windows
  `--format cloud-init` refusal no longer tells macOS to use PowerShell.
- **`hv provision tokens [--all]`** lists the tokens this API key minted
  (`TOKEN  KEY  STATUS  USED  EXPIRES  EPHEMERAL  LABEL  SYSTEMS`); by
  default only those that can still install. **`hv provision revoke
  <token-uuid>`** stops a token (a spent one is a no-op success; exit 5 for
  an unknown uuid).
- **`hv systems wait --token <uuid>`**, a fourth selector: waits for the
  systems that token registered — the first for a 1-install token, all
  `--installs` otherwise (each announced on stderr; a timeout prints those
  found so far, `--json`: in the error details). Exit 5 for a token this
  API key did not mint.
- **`hv systems retire (<system> | --token <uuid>) [--wait]`** retires
  systems this API key's tokens registered (only those): `retired <host>
  (<uuid8>): deleted | pending delete` on stdout, `refused <host>: <reason>`
  on stderr, exit 1 if any was refused; `--json` writes `{retired,
  refused}`. `--wait` retries a still-online refusal every `--interval`
  (10s) until `--timeout` (5m); open sessions are never retried. `--token`
  revokes the token too.
- **Exit codes:** `ERR_PROVISIONING_TOKEN_NOT_FOUND` → 5,
  `ERR_SYSTEM_NOT_RETIRABLE_BY_KEY` → 3, the online / open-sessions /
  already-pending refusals → 1 with the console's detail (open session
  uuids listed one per line).
- `hv guide provision`, `hv examples provision` and the skill bundle
  (`references/provisioning.md`, SKILL.md, `references/commands.md`)
  document tokens, `--ephemeral` and teardown. The bundle digest changes, so
  installed skill folders are rewritten at the next session start.

## v0.5.0

- **The skill ships inside hv.** `hv skill install|status|update` write the
  skill bundle embedded in the binary instead of downloading `skill.zip`
  from the console, so they work offline and a skill folder always
  documents the hv that wrote it. `--console-url` is gone from the skill
  commands. `hv skill status --json` renames `console_digest` to
  `bundle_digest` (the digest of this hv's bundle); human output reads
  `update available: installed <d1>, this hv <d2>`. The `.hv-skill.json`
  marker no longer writes `etag`, `console_url` or `checked_at` (old markers
  still parse), and `~/.config/hv/skills.yaml` no longer writes
  `console_url`. The digest is the console's algorithm, so a folder the
  console installed with the same content stays up to date — no rewrite.
- **Session-start skill sync is local.** `hv session start` and the MCP
  `session.ensure` tool rewrite the nearest hv-installed skill folder
  whenever its digest differs from this hv's bundle: no network, no daily
  throttle. `HV_SKILL_AUTOUPDATE=0` / `skill_autoupdate: false` still turn
  it off.
- **Version check at session start.** `hv session start` and MCP
  `session.ensure` ask the console's public `GET /api/automation/cli/version`
  whether this hv is current, at most once a day per hv version and console
  (cached in `state.yaml`; a refusal is never cached), within 3 s, never
  failing the start on an error. A newer recommended hv prints the console's
  one line on stderr (`--json` too; stdout is unchanged); `session.ensure`
  adds `cli_update: {current, recommended, action}` to its result. A
  disabled or unknown hv stops with exit 10 before any other call
  (`session.ensure`: a tool error, no session). Off: `HV_VERSION_CHECK=0`
  or `version_check: false` in `config.yaml`. Dev builds skip it. No other
  command checks.
- **Exit code 10: upgrade required.** This hv version is disabled or unknown
  on the console; run `hv upgrade`. The console's 426
  `ERR_AUTOMATION_CLI_UPGRADE_REQUIRED` maps to it from any command (the
  message is the console's, with the install command), and `hv systems
  wait` stops polling at the first one. MCP passes the detail through
  unchanged.
- **`hv upgrade [--check]`.** Installs the console's recommended hv over the
  running one (symlinks resolved): downloads the public artifact, checks its
  sha256, extracts `hv` (`hv.exe` from the Windows zip), checks the new
  binary reports the recommended version, swaps it in by rename (Windows
  moves the running `hv.exe` aside to `hv.exe.old`, removed at the next
  start), then runs the new binary's `hv skill update --all --yes` and
  prints the release notes. No credentials needed; honours `--console-url`,
  `--json`, `--dry-run`. `--check` downloads nothing: exit 0 current, 1
  update available, 10 upgrade required. Exits 7 unreachable, 8 checksum /
  archive / version mismatch (nothing is replaced), 1 when the binary's
  directory is not writable (rerun with `sudo` or use the printed install
  command), 78 when the console recommends no hv for this OS/arch.
- **MCP `upgrade` tool** in the `core` toolset (`check_only` for the check):
  the same body as `hv upgrade`, plus a note that the running MCP server
  keeps the old hv until it is restarted. `core` is now 26 tools; its
  `tools/list` budget rose to 32 KB.

## v0.4.6

- **Calls ride out a venue restart.** When the console answers 503
  `ERR_AUTOMATION_SYSTEM_RECONNECTING` (the call was not sent: the system is
  finding a venue again after its relay restarted), `hv` waits the
  `Retry-After` the console gives (1–15 s, 5 s if absent) and sends the call
  again, for up to 90 s, whatever the method: nothing ran, so repeating a
  POST is safe. One line goes to stderr when the first wait starts
  (`system is reconnecting to HyperView; retrying for up to 90s…`); stdout
  and `--json` output are unchanged. Under `hv mcp serve` the wait is silent.
  The waits do not eat the per-request deadline: each attempt gets the full
  30 s (or exec's / file transfer's own). Ctrl-C stops a wait at once. If
  the system is still reconnecting after 90 s the console's error comes back
  as before (exit 6), its detail saying so. `ERR_AUTOMATION_SYSTEM_UNREACHABLE`
  (the action may have run) is still never retried on a POST.
- **`hv provision keys`.** Lists the installation keys this API key may use
  to install the HyperView server on new VMs: `NAME  FOLDER  OWNER  IN SCOPE
  UUID`. IN SCOPE says whether systems installed with that key will be
  reachable by this API key. Keys an admin has not allowed automation to use
  are not listed. No key available → exit 5 with a message saying an admin
  can create one or enable "automation allowed". `--json` passes the
  console's response through.
- **`hv provision install-command --os linux|macos|windows`.** Prints the
  HyperView server install command for one OS, and nothing else on stdout,
  so `$(hv provision install-command --os linux)` captures it. `--format
  command` (default: bash for Linux/macOS, PowerShell for Windows), `url`, or
  `cloud-init` (a `#cloud-config` / `runcmd` block; Linux only — Windows and
  macOS exit 1 with a hint). `--key <name|uuid>` picks the key, matched by
  the console; without it hv uses the only key available, and with several
  lists them on stderr and exits 1 rather than guess. A key whose systems
  this API key could not reach prints a one-line warning on stderr and still
  exits 0. `--json` adds `selected_os` and `text` to the console's response.
  Exit codes: `ERR_INSTALLATION_KEY_NOT_FOUND` → 5,
  `ERR_INSTALLATION_KEY_AUTOMATION_NOT_ALLOWED` → 3 (the console's "an admin
  can enable it" detail is the message), `ERR_INSTALLATION_KEY_AMBIGUOUS` → 1
  with the candidate keys listed. `--dry-run` prints the planned GETs.
- **`hv systems wait (--host | --ip | --name) [--online]`.** Polls until a
  newly installed system appears in scope (and is online, with `--online`),
  then prints it as `hv systems get` does; several matches are all printed
  (a `--json` array). `--timeout` (default 10m) elapsing exits 1, the code
  `hv approvals wait` uses for its local timeout — no new exit code.
  `--interval` defaults to 10s, minimum 2s. The help warns that a cloud VM's
  host name may differ from the VM name, so `--ip` is the safer key.
- **`hv guide provision`.** New topic, "Provisioning new systems": pick a
  key, install at first boot, the URL is a credential, the SSH/WinRM
  fallback, wait for registration, and that tearing a VM down leaves its
  system record behind. `hv examples provision` has three examples and
  `hv examples systems` one for `wait`. The `hv guide` and `hv examples`
  footprint budgets were raised by the growth, rounded up to the next KB.

## v0.4.5

- **Drag-by-element examples that work.** The `hv input drag` help,
  `hv guide`, `hv examples input` and the skill now show
  `--from-element Firefox --to-element Applications --window Firefox
  --from-role image --to-role image`; `--app Finder` alone was ambiguous on
  macOS (the window's icon, the volume's desktop icon and the window title
  all match "Firefox"). The Trash example is gone: Finder icons have the role
  `image`, not `icon`, and the Trash is in the Dock, which hv cannot search.
  The help says why to scope to the window and give each end's role.
- **The ambiguity error names the end's own flags.** A drag end that matches
  several elements now says `--from-role and --app/--window` or
  `--to-role and --to-app/--to-window (or --app/--window)` instead of
  click's `--role`; MCP `input.drag` says `from_role` / `to_role` and
  `window` likewise. Click is unchanged. No behaviour change.

## v0.4.4

- **`hv input drag` by element.** `--from-element NAME --to-element NAME`
  finds both elements and drags from the centre of the first to the centre
  of the second, composed in the CLI like `hv input click --element` (no
  server change: the request is still a display and a list of points). Each
  end must match exactly one on-screen element; narrow with `--from-role` /
  `--to-role`, `--app`, `--window` or `--exact` (all scope both ends).
  `--to-app` / `--to-window` scope the drop end instead, for a target in
  another application. Both elements are required together and replace
  `--point` / `--display`; when they sit on different displays the drop point
  carries its own display. An end that fails is named (`--from-element: no
  element named ...`, ambiguous -> exit 1, not found -> exit 5). Output (and
  `--json`, as `from` / `to`) names both elements and the points used.
  `--duration-ms`, `--modifiers`, `--button`, `--say`, `--wait`, `--observe`
  and `--intent` work as before. MCP: `input.drag` takes `from_element`,
  `to_element`, `from_role`, `to_role`, `app`, `window`, `exact`, `to_app`
  and `to_window` in place of `points` / `display_id`. `hv guide` and
  `hv examples input` have an example. The MCP `tools/list` budget was
  raised by the growth, rounded up to the next KB.
- **`hv file get` on a binary file says `--binary`.** The error read "use
  mode=binary", the server's name for what the CLI calls `--binary`; it now
  says "retry with --binary". The MCP tool keeps `mode=binary`.
- **`gone:window` waits print right.** A `--wait gone:window --wait-app X` with
  no window name printed `wait window -> matched`; it now prints `wait
  gone:window`.
- **Secure-input refusals name the field.** `ERR_AUTOMATION_SECURE_INPUT` in
  text mode now says which field in which app has focus (`refused: password
  field "Password" (role secure_text_field) in Safari has focus - pass
  --allow-secure only if the person asked you to type there`). Fields the
  server did not report are left out.

## v0.4.3

Support for HyperView server 4.3.28.0 fields. Each new request field is sent
only when you set it, and a system running an older server answers with
exit 78 ("the remote system's software is too old") rather than ignoring it.

- **`hv screenshot --include-narration`.** Keeps the narration bar (the
  caption `hv say` draws) in the captured image. The server now leaves the
  bar out by default, so a screenshot shows the screen, not the caption.
  `hv guide narration` and `hv say --help` said the bar never appears in
  screenshots; they now describe this. MCP: `include_narration` on
  `screenshot`.
- **`--wait-app <process>` on every `--wait`.** Scopes a `window:`,
  `element:` or `text:` wait to one process (forgiving match). With it,
  `window` takes no name, so `hv wait --wait window --wait-app
  CoreServicesUIAgent` catches an untitled dialog. Refused for `process:` and
  `stable`, and without `--wait`. MCP: `wait_app` on the `wait` tool and every
  tool that takes `wait`.
- **`--allow-secure` on `hv input type`, `key` and `key-down`.** From server
  4.3.28.0 keyboard input is refused while a password field has focus
  (409 `ERR_AUTOMATION_SECURE_INPUT`, naming the app, element and role).
  `--allow-secure` skips that check; pass it only when the person asked for
  the typing. `key-up` has no such check. MCP: `allow_secure` on
  `input.type`, `input.key` and `input.key_down`.
- **`hv exec` reports a dialog that stopped it.** When the OS puts up a dialog
  (a permission prompt, say) the reply carries `blocked_by` and `prompt_text`,
  `exit_code` is -1 and the command did not run. `hv exec` now says so on
  stderr, prints the dialog text, and says to answer the dialog and run it
  again; `--json` carries both fields (additive; output schema stays "1").
  The `exec` MCP tool relays them and its description explains them.
- **`hv window list` marks dialogs.** A DIALOG column appears when the server
  flags a system or application modal dialog; `--json` windows carry
  `dialog` (also in `hv inspect` / system-info windows and the `window.list`
  tool). No dialog, no column.
- The MCP `tools/list` and help-page footprint budgets were raised by the
  growth, rounded up to the next KB.

## v0.5.3

Full parity with the backend `/automation/*` surface — every action now
has a CLI command and a matching MCP tool.

- **`hv mcp install --client=claude-desktop`.** Claude Desktop joins
  claude-code, cursor, windsurf and cline as an install/uninstall target
  (user scope only). The entry goes into `claude_desktop_config.json` under
  the OS config directory: `~/Library/Application Support/Claude/` on macOS,
  `%APPDATA%\Claude\` on Windows, `~/.config/Claude/` on Linux. The
  post-install hint now leads with `hv auth login`, since Claude Desktop
  launches hv without your shell environment and `hv mcp serve` reads the
  credentials that login saves; exporting `HV_API_KEY`/`HV_ACCOUNT_UUID`
  stays as the alternative. Claude Desktop installs end with a reminder to
  quit and reopen the app. `env.HV_CONSOLE_URL` is now written only when the
  console differs from the binary's compiled default (from `--console-url`
  or an exported `HV_CONSOLE_URL`), so a default install writes no `env`
  block.

- **Ambiguous system names now list alias, host and IP.** When a name
  matches more than one system, `hv session start`, `hv approvals request`,
  `hv systems get` and `hv inspect` all print the same candidate table:
  ALIAS, HOST, IP, UUID, FOLDER, ONLINE, LAST HEARTBEAT. Cloned VMs share a
  hostname, so the old single NAME column often printed identical rows; the
  IP and online status are usually what tell them apart. `hv inspect`
  previously printed only the count.

- **`hv session start <name>` and `hv inspect <name>` ignore offline
  matches.** An offline system cannot host a session, so these commands
  (and the `session.ensure` and `inspect` MCP tools) decide ambiguity over
  the online matches only. One online match among several stale
  registrations is now picked automatically. Several online matches list
  only those, with the offline count in the summary line (the MCP result
  carries it as `offline_not_shown`). A name whose every match is offline
  exits 5 with `"<name>" matched N systems but none is online`. A UUID, or
  a name with a single match, is used as before. `hv systems get` and
  `hv approvals request` still list every match.

- **`hv skill status` and `hv skill update`: know when an installed skill is
  stale.** `hv skill install --client=claude-code` now writes a
  `.hv-skill.json` marker into the skill folder (the bundle's content digest,
  ETag, console, client, scope, hv version) and records the folder in
  `~/.config/hv/skills.yaml` (entries whose folder is gone are pruned on
  read). It also replaces the folder instead of extracting over it, so a file
  the bundle no longer ships is removed; the new bundle is unpacked beside the
  old one first, so a failed download leaves the old copy intact.
  `hv skill status` asks the console with one conditional request (the console
  now sends an ETag on `skill.zip`; 304 when current) and prints
  `up to date`, `update available: installed <a>, console <b>`,
  `unmanaged (no marker)` or `not installed`; `--json` carries
  `path`/`installed_digest`/`console_digest`/`up_to_date` per folder, and
  `--check` exits 1 when any folder is out of date or could not be checked.
  `hv skill update` re-installs each out-of-date managed folder (asks first;
  `--yes` to skip) and lists the files added, changed and removed; a folder
  without a marker is never touched. `--all` on either covers every folder in
  the registry — one command refreshes the copies in every project. Folders
  installed by an earlier hv have no marker: run `hv skill install` once more
  to manage them. Needs a console that sends the skill ETag.

- **`hv session start` keeps the installed skill current.** Before it opens
  the session (and so does the MCP `session.ensure` tool), hv checks one skill
  copy — the nearest `.claude/skills/<skill>/` with a `.hv-skill.json` marker
  walking up from the working directory, else `~/.claude/skills/<skill>/` —
  with one conditional `skill.zip` request (3 s timeout), and replaces it when
  the console serves a newer bundle. The check is skipped for 24 h after the
  last one unless hv itself was upgraded (the marker now records
  `checked_at`). A refresh prints one stderr line in human mode
  (`note: hv skill "hyperview" updated (<old> → <new>) in <path>; …`);
  nothing on stdout or in `--json`. It never fails or changes the exit code
  of the session start; `--verbose` says what it did, `--dry-run` skips it,
  and a folder without a marker is never touched. Claude Code loads skills
  when a conversation starts, so the refreshed copy is read by the next one.
  Turn it off with `HV_SKILL_AUTOUPDATE=0` or `skill_autoupdate: false` in
  `~/.config/hv/config.yaml`.

- **`hv skill install --client=claude-code` now defaults to user scope**
  (`~/.claude/skills/<skill>/`): one copy serves every project and is the one
  `hv session start` usually refreshes. `--scope project` still installs a
  per-repo `.claude/skills/<skill>/`, which wins for sessions started inside
  that repo. `hv skill status|update|uninstall` follow the same default.

- **`--session current` is gone.** It was an alias for omitting the flag:
  every command that takes `--session` already defaults to the session
  pinned by `hv session start` / `hv session use`. The word is now passed
  through as a literal UUID (so it fails with exit 5 like any unknown
  session), the flag help no longer advertises it, and the guide, examples
  and skill bundle no longer type it on every command. Pass
  `--session <uuid>` only to target a session other than the current one.

- **`hv session start` drops `--capabilities` and `--ttl`.** Neither did
  anything: the backend's create-session request takes only the system and
  `--task`, so both were sent nowhere and only printed a "not yet accepted by
  the backend" note. Nothing replaces them; capabilities and the idle TTL are
  server-resolved, as they always were. Passing either is now rejected
  (exit 1).

- **The global `--quiet` and `--no-color` flags are gone** (and the
  `HV_NO_COLOR` env binding with them). `--no-color` did nothing: hv emits no
  ANSI colour at all. `--quiet` did nothing except hide the truncation notice
  of `hv systems list`, and nothing replaces it: the notice is now always
  shown on stderr in human mode (`--json` carries the same fact in
  `truncated`). Passing either is now rejected (exit 1).

- **Fix: the served discovery stub matches the CLI's.** The copy the console
  serves at `/api/automation/cli/skill.md?variant=stub` still taught
  `hv help <topic>` and `hv help output` (the command is `hv guide`), said
  system names resolve by prefix (they match a case-insensitive substring of
  host name, alias or IP) and listed an outdated topic set. Both stubs
  (`hyperview` and `desktopagent`) are now one text in both places, and a
  drift test on each side fails when they differ.

- **`hv help <topic>` works.** `hv help` now resolves a full command path
  first (`hv help systems list` prints exactly `hv systems list --help`),
  then a guide topic (`hv help output` prints `hv guide output`, `--json`
  included); anything else exits 1 naming the valid topics. A command path
  wins over a topic of the same name, so `hv help capabilities` is the
  command's help. Bare `hv help` is still the root help.

- **Fix: `hv file get` no longer reports success on a short read.** A file
  over the console's 10 MiB per-call cap used to come back truncated (a 12 MB
  file wrote 10,485,760 bytes, exit 0, although the response said `eof:
  false`). `get` now stats first; a file over 10 MiB is read in 8 MiB binary
  chunks until `eof`, written to `--output` through a temp file that is only
  renamed into place once complete (or streamed to stdout; with `--json`, one
  envelope whose `content` is the whole file in base64). Any read whose bytes
  disagree with `total_size`, or that ends without `eof`, exits 8 with
  "short read of <path>: got N of M bytes" and saves nothing.

- **`hv file put` splits large files.** Files up to 4 MiB keep the single
  write. Larger files always go binary in 4 MiB chunks: a `write`, then
  `append`s, in order, with a "4/12 MiB" progress line on stderr and
  `--create-parents` / `--say` on the first chunk only. The first failed chunk
  stops the upload and is named by its byte range ("chunk 2/3 (bytes
  4194304-8388607 of 12582912) failed …"). `ERR_AUTOMATION_FILE_TOO_LARGE`,
  `ERR_HTTP_PAYLOAD_TOO_LARGE` and HTTP 413 now map to one message explaining
  the 10 MiB per-call cap (still exit 1). With `--request-approval`, only the
  first chunk can be put in front of an approver.

- **File transfers get a 120 s per-call timeout.** File read/write calls
  (get, put, stat, list, append and the other file verbs, CLI and MCP) are no
  longer bounded by the 30 s default; a 10 MB put took 28.9 s on staging.
  Every other call keeps 30 s.

- **`--shell` defaults to the target's native shell.** `hv exec` and
  `hv spawn` (and the MCP `exec` / `spawn` tools) used to send `shell: "bash"`
  on every command-mode call, so `hv exec -- echo hi` on Windows failed with
  `ERR_AUTOMATION_UNSUPPORTED_SHELL`. `shell` is now sent only when given, and
  the console fills cmd on Windows, bash elsewhere. The value is checked
  locally against bash, sh, cmd, powershell, pwsh (case-insensitive; anything
  else exits 1 before a request is made). Scripts that relied on bash on a
  Windows target must now pass `--shell bash`.

- **`hv spawn`: window in the response, `--no-bring-to-front`.** On server
  4.3.27.0+ a GUI app launched with `--program` comes to the front by itself
  and the response names its window: "Spawned PID 8504 (window 4, focused).";
  `window_id` and `focused` ride `--json` and the MCP spawn tools. The line is
  unchanged on older servers. `--no-bring-to-front` sends
  `bring_to_front: false` (true is never sent, so older servers are
  unaffected). `--wait window:<name>` is still how to wait until the app is
  ready. The "server too old" message now lists `--no-bring-to-front`
  4.3.27.0+. The MCP `spawn`, `spawn.program` and `spawn.script` tools take
  `bring_to_front` (only `false` is forwarded). A 4.3.27.0+ server waits up
  to 5 s for a window before answering a spawn, so the guide, `hv spawn
  --help` and the skill tell agents to pass `--no-bring-to-front` /
  `bring_to_front: false` for background processes (ffmpeg, recorders,
  servers).

- **`--window` takes a title.** `hv screenshot --window`, `hv input click
  --element … --window`, `hv ui find|tree --window` and the window verbs
  (`get`, `focus`, `move`, `resize`, `minimize`, `maximize`, `restore`,
  `close`) accept a window id as before, or a title resolved with one window
  list call: an exact title wins, then a case-insensitive whole title,
  prefix, then substring. Several matches exit 1 listing `id  title`; none
  exit 5. A title is resolved even under `--dry-run` (a read-only list).

- **`X-HV-Client` request header.** Every API request now says which
  transport made it: `cli` for `hv <command>`, and `mcp; client=<name>` under
  `hv mcp serve`, where `<name>` is the `clientInfo.name` of the agent's MCP
  initialize request (printable ASCII, at most 64 characters), or plain `mcp`
  when the agent sent none. The backend uses it to tell CLI from MCP use and
  which agents connect. `User-Agent`, the output envelope and exit codes are
  unchanged.

- **New: OS permission errors and `os_permissions` in system info.** On macOS
  (TCC) and Wayland (portals) a system can be online while its OS refuses
  screen capture or input injection. Those calls now exit 3 with
  "the remote system's OS has not granted HyperView the <permission>
  permission — not a HyperView policy; retrying won't help." followed by the
  server's fix text (backend code `ERR_AUTOMATION_OS_PERMISSION_MISSING`; MCP
  relays the code, fix text and context unchanged). `hv session start`,
  `hv inspect` and `hv system-info` print an "OS permissions:" line and
  "→ enable in <setting>" for each permission not granted; nothing is printed
  on Windows/X11 or older servers. Additive; the CLI never blocks an action on
  this block.

- **New: `hv session actions <session-uuid>` — the action log of a session.**
  One row per tool call, oldest first, from GET
  `/api/automation/session/{uuid}/actions`. Columns: TIME, ACTION, KIND,
  OUTCOME, ERROR, MS, INTENT and SUMMARY (per-action detail, trimmed to the
  terminal width; `COLUMNS` overrides it). Takes a uuid, or the usual
  `--session <uuid|current>` chain. Rows page with a keyset cursor: `--limit`
  sets the page size (server default 200, cap 1000) and `--all` follows the
  cursor to the end; a partial read always says so. `--outcome ok|error|denied`
  filters the rows fetched, client-side. `--json` carries the versioned
  envelope with every row exactly as the backend sent it, unknown fields
  included. Only sessions this API key opened are readable — another key's
  session, one a console user started, and an unknown uuid alike exit 5
  ("session not found, or not opened by this API key"), so the endpoint cannot
  be used to enumerate sessions. Read-only: no `--say`, no `--wait`/
  `--observe`, no intent header. Guidance: `hv guide sessions`.

- **Press/release input: `hv input mouse-down | mouse-up | key-down | key-up |
  release-all`, `--modifiers` on click/drag, `--hold-ms` on key.** A click, a
  drag and a key were each one complete press-and-release, so a modifier held
  for a click, a button held while you look, and a key held across calls could
  not be expressed. `mouse-down [--button] [--display --x --y] [--timeout-ms]`
  presses and leaves the button down (the point is all three flags or none —
  none presses where the pointer is); `mouse-up` releases it; `key-down --key
  NAME [--timeout-ms]` / `key-up --key NAME` do the same for one key (a single
  name; a chord exits 1). `--timeout-ms` is always sent, default **120000**,
  checked 1000–300000 client-side (exit 1); every mouse/keyboard call restarts
  it. `release-all` releases everything held on the machine, prints what it
  released, and needs no capability — only a live session. A repeated press
  prints "OK (already pressed — timer restarted)", a release of nothing "OK
  (nothing was held — nothing sent)"; `--json` carries `already_pressed` /
  `was_pressed` as received. `hv input click` (including `--element`) and
  `hv input drag` take `--modifiers ctrl,alt,shift,meta` (aliases folded,
  canonical names on the wire, omitted when empty) held for that one gesture;
  `hv input key --hold-ms N` (1–10000) holds the chord N ms in one call, and
  the client deadline grows by the hold. Held state is per machine, and the
  human always wins: when a person, a viewer or the hold timer released what
  you held, the next input is **not sent** and exits **1** with
  `ERR_AUTOMATION_INPUT_WAS_RELEASED` — the message lists the released keys and
  buttons and says to take a screenshot and repeat from the press (with
  `reason: timeout`, also to send a longer `--timeout-ms`); the `--json` error
  envelope carries the context. Run `release-all` when a run ends or the state
  is unknown. A held letter auto-repeats on Linux, not on Windows. Anything new
  against a server below **4.3.26.0** exits **78**
  (`ERR_SYSTEM_ACTION_UNSUPPORTED_VERSION`) rather than running as a plain
  click; that message now names both versions when the console sends them
  ("needs server 4.3.26.0+ (this system runs 4.3.21.0)"). MCP:
  `input.mouse_down` (with say and wait/observe like the other input tools),
  `input.mouse_up`, `input.key_down`, `input.key_up` and
  `input.release_all` in a new **`hold`** toolset (not in `core`), `modifiers`
  on `input.click`/`input.drag`, `hold_ms` on `input.key`; the 409's context
  reaches the tool result. Only `mouse-down` / `input.mouse_down` take
  `--say` and `--wait`/`--observe` (`say`, `wait`/`observe` over MCP): a
  release or a lone key is too small an action to narrate or observe, and
  `release-all` has no body to carry a message. Guidance: `hv input --help`,
  `hv guide actions`, `hv examples input`.
- **`hv screenshot --no-cursor`, and the `cursor` field.** Server 4.3.26.0
  draws the live pointer into automation screenshots and observe images. The
  response's `cursor` says `drawn` or `none`; `--json` carries it as received,
  and a `none` you did not ask for is noted on stderr ("no pointer drawn").
  `--no-cursor` sends `cursor: false` (nothing is sent without it, so a plain
  screenshot is unchanged on the wire); MCP `screenshot` takes `cursor`.
  `ObserveSpec.Cursor` is settable over the API struct only — no flag yet. An
  explicit `cursor` against an older server exits 78.

- **Post-action wait and observe: `--wait` / `--observe`, and `hv wait`.**
  The actions that open, close, launch or submit something — `hv input
  click|move|drag|scroll|type|key`, `hv clipboard set`, `hv exec`, `hv spawn`
  and `hv window focus|move|resize|minimize|maximize|restore|close` — take
  `--wait <predicate>` (`stable`, `window:`, `element:<name>[/<role>]`,
  `text:`, `process:`, with `gone:` for window/element/text) and `--observe
  <target>` (`tree`, `text:<name>[/<role>]`, `windows`, `window`, `screen`),
  plus `--wait-timeout-ms`, `--no-settle`, `--settle-timeout-ms`,
  `--wait-exact`, `--wait-max-depth`, `--wait-display`, `--observe-exact`,
  `--observe-max-depth`, and `--output`/`--format`/`--width`/`--height` for
  image observes (`--observe-width`/`--observe-height` on `hv window resize`).
  The server runs action → wait → settle → observe in one request, so the
  screenshot after an action is no longer a separate round trip. Human output
  adds one wait line and the observation after the action's line; `--json`
  carries `wait` and `observe` as received. A predicate timeout exits 0 with
  the observation; an observe `reason` is printed, not fatal. The new `hv wait`
  (POST `/session/{uuid}/wait`) runs the same phase with no action in front.
  The MCP action tools gain `wait`/`observe` as **strings** in the same
  mini-syntax the flags take (`wait: "window:Save As"`, `observe: "tree"`),
  with `wait_timeout_ms` / `wait_max_depth` / `observe_max_depth` beside them;
  one parser serves both transports. There is a new `wait` tool, which also
  takes `wait_exact`, `observe_exact`, `settle`, `settle_timeout_ms`,
  `display_id` and the image `format`/`width`/`height`, so nothing the CLI
  flags can express is missing over MCP. A `wait`/`observe` object is refused
  with the string form: the two object schemas were ~4 KB on each of 21 tools
  and half the `tools/list` payload every model request carries. Calls carrying either get a longer client deadline (timeout +
  settle + 10 s, mirroring the console). Each kind adds its read capability
  (`window.read`, `ui.read`, `process.read`, `screen.read`), shown in
  `--dry-run`. Needs server 4.3.21.0+; older systems exit 78. Guidance:
  `hv guide wait`.
- **MCP toolsets: `hv mcp serve --toolsets <list>`.** The whole tool list is
  re-sent to the model on every request, so a client that only needs part of
  it can say so: `core` (the tools a task normally needs), `files`, `windows`,
  `scripts`, `processes`, `desktop`, `narration`, `misc`, `hold`, or `all`. The
  default is `all` — the surface hv has always exposed — so nothing changes
  for anyone who does not pass the flag. A tool outside the chosen sets is
  not registered, so it is absent from `tools/list` *and* uncallable; an
  unknown set name is refused with the valid ones. `hv mcp install
  --toolsets core,files` writes the choice into the client config's launch
  args (without the flag the args are byte-identical to before). `core` is
  25 tools and ≈ 11K tokens against ≈ 20K for `all`. Guidance: `hv guide mcp`.

- **MCP `input.click` clicks by name.** `element`, with optional `role`,
  `app` and `exact`, as an alternative to `display_id`/`x`/`y`: it runs the
  same find-then-click compose `hv input click --element` does, so a named
  target is one tool call instead of `ui.find` → arithmetic → `input.click`.
  Supplying both forms, or neither, is an error, as is a narrowing argument
  with no `element`. An ambiguous name, an element with no on-screen bounds
  and a target with no accessibility tree each answer with what to do next
  rather than clicking blind.

- **Forgiving `hv ui find`, `--exact`, and role synonyms.** Element names now
  match forgivingly on the server (case, whitespace, trailing ellipsis,
  mnemonics; best rank of exact > prefix > substring), and `hv ui find` shows
  the rank in a new MATCH column (`match` in `--json`). `--exact` on `hv ui
  find` and `hv input click --element` (and `exact` on the MCP `ui.find` tool)
  opts back into byte-for-byte names; `--app` is a case-insensitive substring
  of the application name or process; `--limit` goes to 200. The CLI's own role
  whitelist is gone: the server owns the vocabulary, accepts platform synonyms
  (`push_button`, `menuitem`, `checkbox`, `textbox`) and lists the accepted
  names when it refuses one. `hv input click --element` suggests `--exact`
  alongside `--role`/`--app`/`--window` when a name is ambiguous.
  **Breaking for `--json` readers:** element `bounds` from `hv ui find`/`tree`
  are now `{x, y, width, height}` (were `w`/`h`), matching the server and
  console; screenshot `region` keeps `w`/`h`.

- **Breaking: `hv support create --config` is gone.** The flag attached a
  DESKTOP_AGENT "system config" to a support link, but the console has
  retired the config entity — settings now live directly on the
  installation key, and a DesktopAgent has no settings layer at all. The
  create endpoint has no field for it and ignores extra keys, so the flag
  had become a silent no-op: it looked like it selected a config and
  selected nothing. Removed with it: `system_config_uuid` from the create
  request body and from the support-link payload in `--json` output
  (`hv support create|status|list|revoke|wait|end`), and the unused
  `api.ListSupportLinkConfigs` client for
  `GET /api/automation/support-links/configs`, an endpoint the console no
  longer serves. Scripts passing `--config` now fail with "unknown flag"
  rather than being quietly ignored — drop the flag; the link is created
  the same way without it.

- **Fix: `hv inspect <system>` could report a different machine.** It
  probed the pinned current session, or the `--session` passed, without
  checking which system that session was on — so with a current session
  on `ubuntu-desktop`, `hv inspect win11` printed Ubuntu's OS, hostname
  and displays under win11's name and UUID. Inspect now fetches the
  session first. An explicit `--session` (MCP: the `session` argument of
  `inspect`) that is not active or belongs to another system is refused
  with exit 1 (a tool error over MCP) naming both systems. A pinned
  current session is used only when it is active and on the inspected
  system; otherwise inspect opens a temporary session on the target and
  ends it on exit, noting on stderr (human output only) that the current
  session was passed over. `--json` output is unchanged in shape.

- **Fix: the cached JWT ignored which API key it came from.** The JWT in
  `~/.config/hv/state.yaml` was reused whenever the account UUID and
  console URL matched, so switching `HV_API_KEY` (or `--api-key`) to a
  second key on the same account silently kept sending the first key's
  token until it expired — every call ran as the wrong principal, and a
  permission test with a second key proved nothing. State now records
  `api_key_id` (the non-secret `hv_ak_<uuid>` prefix; the secret half is
  never stored), and the cache is reused only for the same account,
  console URL, and API key. A state file written by an earlier version
  has no key id and is treated as a mismatch, costing one extra exchange
  after upgrade. `hv auth status` reports `JWT cached: no` for a token
  belonging to a different key instead of `yes`.

- **Fix: `-ldflags -X` could not flip the compiled-in console URL.**
  `api.DefaultBaseURL` was a `const`, and the linker's `-X` silently does
  nothing to a constant — so the documented "flip to prod via -ldflags"
  escape hatch had never worked, and `release.sh` never passed it anyway.
  Every binary it built pointed at `console-staging.hyperview.net`
  regardless of which console it published to. `DefaultBaseURL` is now a
  `var`, and both build scripts inject it from the new `HV_BASE_URL` env
  knob, which defaults to `HV_CONSOLE_URL` so binaries point at the
  console they are uploaded to. Unset leaves the compiled-in staging
  default.
- **Fix: the published installer wrote the tarball into place instead of
  the binary.** The console's generated `install.sh` downloaded the
  artifact straight to `~/.local/bin/hv`, verified its checksum and
  chmod'd it — but never extracted it, so every install produced a gzip
  file marked executable and `hv` failed with "cannot execute binary
  file: Exec format error". `install.ps1` had the same shape with the
  `.zip`. Both now extract (`tar -xzf` / `Expand-Archive`) and fail
  loudly if the archive holds no `hv`; the checksum is still verified
  against the downloaded artifact, before extraction. Fixed in
  `admin/backend/src/install_script/script_generator.py` — the venue and
  server installers in the same module always extracted, only the two
  CLI generators did not, and nothing covered them.
- **Fix: `scripts/smoke.sh` never ran the installer, and its version
  lookup 422'd.** The smoke test hand-rolled the download and `tar`,
  so it stayed green while the installer users actually run was broken.
  It now has a second stage that pipes the console's real `install.sh`
  through `sh` into a sandbox `HOME`, rejects an installed archive by
  name, and runs `hv --version` on the result. Separately, it queried
  `install-command?platform=LINUX&architecture=AMD64` — the endpoint
  takes `os=`/`arch=` with lowercase values, so every call returned 422
  and the release job would have failed on the first tagged build.
  `SKIP_INSTALLER_CHECK=1` opts out of the new stage.
- **Fix: releases no longer die before the recommend step on the macOS
  rows.** `scripts/release.sh` derived the console's `platform` value by
  uppercasing `GOOS`, which sent `DARWIN`; the console's CLI enum is
  `LINUX`/`MACOS`/`WINDOWS`, so `POST /api/product-versions` answered
  400 `ERR_INVALID_CLI_PLATFORM_OR_ARCHITECTURE` on the fifth target.
  Under `set -e` that aborted the run *after* the linux and windows rows
  had been created but *before* step 7, so an upload appeared to succeed
  while nothing was ever marked recommended. `darwin` now maps to
  `MACOS`. A 409 from the create step (the row already exists from an
  earlier run) now reports what to do instead of failing opaquely, and
  the new `--skip-existing` flag publishes only the targets that do not
  exist yet. Note the row cannot be adopted and finished: a release API
  key holds write-only access to `/api/product-versions` — create,
  artifact and recommend take `requires_permission_or_api_key`, while
  every read route requires a console session — so an existing row's id
  is not discoverable from the script. Targets skipped this way are
  listed at the end of the run as neither uploaded nor recommended.

- **Action narration: say what you are doing, on the screen of the person
  watching.** Server/DA 4.3.1.0 draws a narration bar; `hv` now writes to
  it two ways. Every command that changes something — `input
  click|move|drag|scroll|type|key`, `exec`, `spawn`, `clipboard set`, `file
  put|append|delete|mkdir|move|copy`, `window
  focus|move|resize|minimize|maximize|restore|close`, `desktop
  login|logout|lock|unlock`, `support release-control` — takes `--say
  "<text>"`, which rides in the same request as the action, so the message
  and the thing it describes cannot drift apart (nothing is shown for an
  action that did not run). `--say-sticky` leaves the line up until
  something replaces it; `--say-position` picks one of six anchors. Read
  commands deliberately do not take it: a screenshot cannot show the bar it
  would be announcing itself in.

  The new `hv say "<text>"` covers what no single call describes — a phase
  of work — with `--sticky`, `--duration <ms>` (1000-60000, mutually
  exclusive with `--sticky`), `--position <anchor>`, and `hv say --clear` to
  take the current message down. The bar holds ONE message: a new one
  replaces the previous, and there is no history, so a sticky line needs a
  later message or a clear or it sits on someone's screen. Text is plain and
  capped at 200 code points (so non-Latin text gets the same 200), rejected
  locally with exit 1 before anything is sent.

  `hv support request-control` gained `--reason "<why>"`, shown inside the
  consent dialog itself — the only text the person reads while deciding
  whether to grant control. Same 200-character cap.

  Narration needs the new `ui.notify` capability, which is view-only:
  narrating never requires control, so a DesktopAgent session can be
  narrated before anything is asked for. It also needs server 4.3.1.0+ — an
  older system runs the action normally and reports `message_displayed:
  false` (human output appends "narration not shown"; `--json` carries the
  field), while a standalone `hv say` exits 78. The backend's
  `ERR_SYSTEM_ACTION_UNSUPPORTED_VERSION` maps to exit 78 alongside
  `ERR_AUTOMATION_NOT_IMPLEMENTED`: the remedy is a remote upgrade, not a
  retry. `--dry-run` shows the message in the planned body.

  On the MCP side the same split: an optional `say` string — the line alone —
  on exactly the tools whose CLI twin takes `--say`, plus a standalone `say`
  tool taking `text` / `sticky` / `duration_ms` / `position` / `clear`.
  Placement and pinning are that tool's: on 30 action tools they cost more
  context on every model request than the choice was worth, and a call that
  still sends `say_sticky` or `say_position` is told where they went. A new `hv guide narration` topic explains the
  one-slot model, when to prefer `--say` over `hv say`, and that the bar
  never appears in screenshots though `hv ui tree` reports it as a panel
  named "HyperView Assistant".

- **Session task, and intent on the approval request.** Two additions to
  what an agent states about itself, both read by the guardian and by the
  human deciding an approval.

  `hv session start --task "<one line>"` says what the session is being
  opened to do. It rides the create body as `task` (omitted entirely when
  unset, so a console that predates the field sees the request it always
  saw), comes back on every session read, and is shown by `hv session get`
  and — as a `TASK` column that appears only when some session has one — by
  `hv session list`, as well as in `--json`. Validated like `--intent`:
  trimmed, blank treated as absent, capped at 500 code points, and an
  over-length one is exit 1 before anything is sent. The MCP
  `session.ensure` tool takes the same value as an optional `task`
  argument.

  `--intent` now rides `POST /automation/approvals` as well as the action
  routes, so the note is recorded on the approval row rather than only on
  an action log the approver may never read. Two paths reach it: the
  automatic request from `--request-approval` now carries the intent of the
  call that was blocked (previously it was built on the command's own
  context and lost it), and `hv approvals request` gained its own
  `--intent`, alongside `--reason` — reason argues for the grant, intent
  states what you are doing. Same argument on the MCP `approvals_request`
  tool. Every `--intent` help line now says both where the value lands and
  that a person reads it as your stated claim.

- **Per-action intent: say *why* an action happened, on the action
  itself.** Every action command takes an optional `--intent "<one
  line>"`, sent as the `X-HV-Intent` request header and journaled on the
  session's action log, where the people who own the system read it. The
  console strips it before relaying, so it never reaches the remote
  machine. It is optional everywhere and advertised in exactly two
  places, because those are the two where the action alone does not say
  enough: `hv screenshot --intent "expect File menu open"` (a stated
  expectation separates a verification screenshot from an observation
  one, and flags the ones that should have been an `hv ui` call), and
  `hv exec --intent "why this command"` when the command's purpose
  wouldn't be clear to someone reading the log. Everything else — login,
  unlock, spawn, ui, mouse, keyboard, window, and the two DesktopAgent
  control commands — already says what it is, so the flag is there without
  being advertised. The commands carrying it line up with the backend
  routes that accept the header (plus `hv approvals request`, below);
  `hv session end` is not one of them, because it closes a session with
  `DELETE /session/{uuid}` rather than the DesktopAgent stop route. On the
  MCP side the same split is structural: `intent` is a declared optional
  property on `screenshot`, `exec`, `exec.script`, `exec.program` and
  `approvals_request` only; on every other tool it is silently ignored
  rather than declared.

  The value is capped at 500 characters (code points, not bytes, so
  non-Latin text gets the same 500). The CLI trims it, treats blank as
  absent, and rejects an over-length one locally with exit 1 before any
  request is made; a backend `ERR_AUTOMATION_INVALID_INTENT` maps to the
  same exit 1 with the backend's detail. The header is constructed in one
  place — `api.Client.Do`, from an intent carried on the context
  (`api.WithIntent`) — so the CLI and the MCP server cannot drift, and
  `--verbose` prints the header so you can confirm what will be recorded.
  It is scoped to the action call itself: the JWT exchange runs under the
  same context but never carries it. `hv` never names the header in its own
  output — `--verbose` reports it as `intent: <value>`, the same word the
  flag uses.

- **`--online-only` is enforced by the CLI, and `hv systems list` no
  longer stops at the first page.** The flag was passed straight through
  to `GET /automation/systems?online_only=true` and trusted; the console
  validates the parameter and then ignores it, so `hv systems list
  --online-only` printed 50 rows of which 44 were offline — stale
  registrations dating back months. The CLI now re-applies the filter to
  the rows it decodes (on `online`, which the backend computes from the
  same heartbeat its own SQL filter uses, so the two cannot disagree),
  and keeps sending the query param so a working backend still saves the
  round trips. Independently, a page from that endpoint holds at most 50
  systems and the CLI only ever read the first one: on an account with 91
  systems, one online box was unreachable by `hv systems list` and by
  name resolution no matter which filters were used. `hv systems list`,
  `hv systems get`, every `<uuid-or-name>` argument, and the MCP
  `systems.find` tool now follow the cursor to the end (capped at 2000
  systems). `--limit` changes meaning with this: it is the maximum number
  of systems returned in total, not the page size, and `0` now means
  "every match" rather than "one server-default page". When a result is
  capped the human output says so on stderr; `--json` reports it in
  `truncated` as before. **This is a client-side workaround for a backend
  bug** — the `online_only` SQL filter is present and correct in the
  backend source, so the deployed console-staging build is the thing to
  check; the CLI keeps the guarantee either way.

- **`hv systems list` gains a HOST column, and the `hv systems get`
  multi-match table now shows HOST, ONLINE, and LAST HEARTBEAT.** Name
  resolution matches host name and IP as well as alias, but every table
  showed only the alias — so a system whose alias differs from its host
  name was invisible when scanning the list, and in a multi-match
  disambiguation the row that matched on host name read as noise while
  nothing distinguished the live system from stale duplicate
  registrations. (Found in the field: an online box aliased "at GCP"
  with host name ubuntu-desktop was repeatedly passed over in favor of
  two stale offline rows literally named ubuntu-desktop.) `--json`
  output is unchanged — it always carried the full records.

- **BREAKING — the approval request endpoint moved; this release requires
  a Phase 3 backend.** `hv approvals request` now calls
  `POST /automation/approvals` (system-scoped, session-less); the Phase 2
  route `POST /automation/session/{uuid}/approvals` is gone. **The CLI and
  the backend must ship in the same release window**: this build's approval
  requests fail against a Phase 2 console, and a Phase 3 console rejects
  the previous build's. Against an un-upgraded console the failure is
  explicit — "this console does not support system-scoped approvals yet
  (backend Phase 3 required)", exit 6 — rather than a bare 404. Everything
  outside `hv approvals` / `--request-approval` is unaffected.
- **Approvals are keyed to (API key, system), not to the session.** A
  grant now survives the session that triggered it: if a session idles out
  while a decision is pending, reopen it and retry — the approval still
  applies. `hv approvals request` takes `--system <name-or-uuid>` (falling
  back to the current session's system, so the Phase 2 form keeps working),
  needs no live session, and `hv approvals list` reports the (key, system)
  picture. One request may be open per (key, system);
  `ERR_APPROVAL_ALREADY_PENDING` is reworded to match.
- **New: `--request-approval` on the commands that can be blocked** —
  `hv exec`, `hv spawn`, `hv file` write ops, `hv clipboard set`, and
  `hv desktop login/logout/lock/unlock`. The command attempts the call; if
  the gate refuses it, the CLI asks a human to approve *that exact call*,
  re-sending the identical payload and echoing the 403's `request_hash` so
  the backend can confirm both describe the same call. The approver reads
  the real command line / file path + digest / clipboard preview instead of
  a capability code (credentials and file bodies never leave the machine in
  the request). It still exits 9 — the call did not run — and prints the
  approval uuid plus "re-run this exact command". `--approval-reason
  <text>` carries the justification. The flag is inert when the call is
  allowed, and `--dry-run` still prints only the tool call's plan.
- **New: bound vs blanket is visible.** `hv approvals status` shows the
  canonical call a grant covers (plus `Single use: yes` when the approver
  narrowed it to one shot) or "every `<codes>` call on this system until
  the grant expires"; `hv approvals wait` says which of the three widths
  was granted; `hv approvals list` marks rows `[exact call]` or
  `[capability-wide]`.
- **New: `session.open`.** When an account gates it, `hv session start`
  exits 9 naming `session.open` before any traffic reaches the machine.
  Request it with `hv approvals request --system <sys> session.open`, wait,
  then start again. It is deliberately absent from the bundled capability
  registry — it never appears in a resolved capability set, so listing it
  would permanently mislabel it as denied in `hv capabilities check`.
- **New error mapping: `ERR_APPROVAL_REQUEST_INVALID` → exit 1**, carrying
  the backend's reason (wrong capability count, unbindable capability,
  invalid payload, or an echoed hash that disagrees with the backend's).
- **MCP: `approvals_request` gains `system` and an optional `request`
  block** ({capability, payload, request_hash}), passed through verbatim —
  an agent already holds the payload it sent to the blocked tool.
  `approvals_status` returns `request_payload`, `single_use` and
  `system_uuid`. Tool-call errors now carry the backend's `context` in the
  error text, so `request_hash` (and e.g. the display list on an ambiguous
  screenshot) reaches the client instead of being dropped.

- **New: `hv approvals` — human approval for gated capabilities (Advanced
  Security).** When an API key is strict (account floor or the key's own
  `security_mode`), capabilities the key is granted still need a person's
  approval before use. `hv approvals request <capability>… [--reason]
  [--wait]` asks (one open request per session — batch the codes;
  `--reason` is shown verbatim to the approver), `hv approvals wait <uuid>`
  blocks on the decision (5s poll), `hv approvals status <uuid>` is the
  non-blocking read (exits 0 whatever the verdict), and `hv approvals list`
  shows the session's open requests and live grants. Backend:
  `POST /automation/session/{uuid}/approvals`,
  `GET /automation/approval/{uuid}`. MCP gains `approvals_request` and
  `approvals_status`; `wait` is deliberately CLI-only (a long-blocking call
  is a poor fit for a tool call — agents poll status).
- **New exit code 9 — approval required.** A tool call blocked by the gate
  returns `ERR_AUTOMATION_APPROVAL_REQUIRED` → exit 9, with a message
  naming the gated capability and either the existing request's
  uuid/status or the `hv approvals request` command to run. Distinct from
  a capability denial (exit 3) because the remedy is a request-and-wait,
  not a policy change. `hv approvals wait` exits 0 on APPROVED, 3 on
  DENIED/REVOKED, 1 on EXPIRED or a local `--timeout` (which leaves the
  request open). Also mapped: `ERR_APPROVAL_ALREADY_PENDING` (exit 1,
  carries the open uuid), `ERR_APPROVAL_NOT_REQUIRED` (exit 1, names the
  offending codes), `ERR_APPROVAL_NOT_FOUND` (exit 5).
- **Changed: `hv capabilities check` now reports three states.** `granted`
  is what works right now — the response's capabilities **minus**
  `approval_required`, which is now its own bucket, with a
  `hv approvals request` hint when non-empty. `dangerous_granted` is
  computed from the usable-now set, so an approval-gated dangerous key is
  no longer advertised as reachable. `denied` is unchanged. A non-strict
  key returns an empty `approval_required` and output identical to before.
  The same bucketing applies to the `capabilities.check` MCP tool, and
  `hv inspect` gained a "Requires approval" line.
- **Fixed: the bundled capability registry was missing `session.record`**
  (dangerous) — registry-driven buckets would have reported it as denied
  when the backend returned it.
- **Fixed: stale `hv guide` topic lists.** The overview body and
  `hv guide --help` omitted `actions`, `support`, and (now) `approvals`;
  both lists are now covered by tests that fail on drift.
- **New: `hv auth login` warns on over-permissioned API keys.** The auth
  exchange now returns the key's permission codes and labels, and login
  lists any permission beyond `UAUTO` ("Use automation") and `CSL`
  ("Create DesktopAgent support links") and asks for confirmation before
  caching anything. The prompt defaults to No; declining writes neither
  `config.yaml` nor `state.yaml` and exits 1. Handing an AI agent a
  do-everything key is the case this guards against. A key missing
  `UAUTO` gets an informational note but still logs in. Consoles that
  don't report permissions (older than this change) skip the check
  entirely, so version skew is safe in both directions.
- **New: DesktopAgent session control — `hv support
  request-control|release-control|end`** (no capability — consent
  mechanics, not tool calls; backend
  `POST /automation/session/{uuid}/connect-mode-request|connect-mode-release`
  and `POST /automation/support-link/{uuid}/end`; needs the DA from server
  4.0.8.0+, older agents exit 78). `request-control` raises the Allow/Deny
  consent prompt on the person's screen and returns immediately — the
  answer surfaces as the session's `da_mode` flipping to `CONTROL`
  (`hv capabilities check`); a deny changes nothing. `release-control`
  hands control back with no prompt. `end <link-uuid>` closes the person's
  agent remotely (short on-screen countdown, then the exe exits and
  deletes itself); poll `hv support status` until `ENDED`. New end-path
  error mappings: `ERR_DA_LINK_NOT_ENDABLE` (exit 1),
  `ERR_DA_SESSION_NOT_LIVE` (exit 1), `ERR_DA_STOP_NOT_SUPPORTED`
  (exit 78), `ERR_DA_STOP_FAILED` (exit 6).
- **Renamed error code: `ERR_AUTOMATION_DA_VIEW_ONLY` →
  `ERR_AUTOMATION_VIEW_ONLY`** (server 4.0.8.0 — the behaviour is not
  DA-specific). Same exit 3; the message now points at
  `hv support request-control` instead of "ask the person". The old code
  is still mapped for pre-4.0.8 servers.

- **New: application discovery — `hv apps list`** (MCP: `apps.list`;
  capability `system.apps`; backend `POST /automation/apps`). Enumerates
  the OS desktop/launcher registry (freedesktop `.desktop` entries on
  Linux; Start Menu shortcuts, App Paths registry, and AppX packages on
  Windows) — not the package manager, so only user-launchable apps appear.
  Every entry carries a ready-to-use `launch.spawn_argv` that feeds
  `hv spawn --program` / `spawn.program` verbatim: "I need a drawing app"
  to a running process in two calls, no `exec which` guessing loop.
  Server-side filters: `--filter` (case-insensitive substring on name and
  program basename), `--category` (freedesktop category, mainly Linux),
  `--include-hidden` (NoDisplay/Hidden desktop entries). An empty list is
  a success; `ERR_AUTOMATION_APPS_UNAVAILABLE` (exit 6) signals a real
  enumeration failure. The bundled capability registry gains `system.apps`.
- **New: accessibility UI automation — `hv ui find|tree|get-text`** (MCP:
  `ui.find` / `ui.tree` / `ui.get_text`; capability `ui.read`). Locate
  on-screen elements by accessibility name/role (normalized cross-platform
  vocabulary: `button`, `menu_item`, `edit`, `tab_item`, …) instead of
  hunting pixels in screenshots. Elements carry display-local bounds the
  mouse path can click and an opaque id `get-text` reads without a
  screenshot. Password-role element values always arrive as `[redacted]`.
  Target-side accessibility failures are never silent: an empty
  `find`/`tree` result carries `accessibility_available` and a machine
  `reason` (`accessibility_bus_unavailable`, `no_accessibility_tree`,
  `target_not_found`, `search_truncated`) in `--json` / MCP output, and
  the human message explains the cause instead of a bare "No elements.".
  A failed `get-text` read maps onto the exit grammar: element missing or
  id stale → exit 5 (`ERR_NOT_FOUND`), accessibility backend unavailable
  → exit 6 (`ERR_BACKEND`), with the reason in the error envelope's
  `details`. `hv input click --element` likewise distinguishes
  "accessibility unavailable" (exit 6) from "no such element" (exit 5).
- **New: click by element name — `hv input click --element NAME`**
  (`[--role R] [--app A] [--window ID]`): runs a `ui find` and clicks the
  center of the single match; zero or multiple matches fail without
  clicking. Needs `ui.read` on top of `input.mouse`.
- **New: `hv desktop unlock --password-stdin`** (MCP: `desktop.unlock`;
  backend auth kind `unlock`): validates the password and clears the lock
  for the *currently logged-in* user — no `--username`, never switches
  users. `no_change=true` when the session wasn't locked. `desktop login`
  keeps its unlock-on-login behaviour for back-compat.
- **Screenshot: the display target is now optional.** With neither
  `--display` nor `--window`, the server resolves a single active display;
  multiple displays return `ERR_AUTOMATION_DISPLAY_AMBIGUOUS` (exit 1)
  with the candidate list in the message and in the `--json` envelope's
  `details.displays`; none returns `ERR_AUTOMATION_NO_ACTIVE_DISPLAY`
  (exit 1).
- **Screenshot: optional `--region x,y,w,h` crop** — an image-local
  rectangle applied server-side before scale/encode (cheaper than shipping
  the full frame). Out-of-bounds or zero-area regions are rejected.
- **Screenshot: the response now carries `session_state`** (`logged_in` |
  `locked` | `logged_out` | `unknown`), read atomically with the frame, and
  `display_power` (DPMS: `on`/`off`/`standby`/`suspend`/`unknown`) where
  the server reports it — a black frame is now self-describing. The human
  output prints a stderr note when the state isn't nominal; both fields are
  in the `--json` envelope. (An idle screensaver still reads `logged_in`.)
- **Screenshot: window-mode captures echo `window_id`** in the `--json` /
  MCP response, alongside the window's `display_id` — a scripted capture
  loop can confirm which window the frame actually came from.
- **`hv system-info` reports `display_power`** where the server sends it
  (servers ≥ 4.0.5): a "Display power:" line in the human output and a
  `display_power` field in `--json` / the MCP `system.info` result.
- **Forgiving key names: `hv input key` aliases now parse server-side.**
  `enter`, `esc`, `del`, `bksp`, `pgup`, `pgdn`, `ins`, `spacebar`, `f5`,
  any casing, and modifier aliases (`control`/`ctl`, `option`/`opt`,
  `win`/`super`/`cmd`/`command`) are accepted as a superset of the
  canonical grammar. Single characters and symbols are never aliased.
  Help/guide/examples updated accordingly.
- **`--json` error envelopes now include the backend's error `context`**
  as `error.details` (e.g. `details.displays` on the screenshot ambiguity
  error), so scripts can branch on structured data instead of parsing
  messages.
- Capability registry: new `ui.read` entry; `system.auth` description now
  mentions unlock (mirrors the backend registry).

- **Fix: a slow POST is never re-sent.** A client-side timeout used to be
  treated as a retryable transport error for every verb, so any `hv exec`
  / `hv spawn` / file write that ran longer than the 30s HTTP timeout was
  aborted and re-executed up to 3 more times on the target system.
  Non-idempotent requests now retry only on dial/DNS failures (where the
  request provably never left the machine). Synchronous exec also sizes
  its HTTP deadline to the remote command's `--timeout` (plus 30s grace;
  10-minute ceiling when unset), so long-running commands can actually
  complete instead of dying at 30s.
- **Fix: the documented `--json` error envelope is now real.** All errors
  in `--json` mode emit `{"error":{"code","message","details"},"exit_code":n}`
  on stderr (previously plain text, despite the documented US-008
  contract). `code` is the backend's error string when one exists
  (`ERR_AUTOMATION_*`), else a stable name derived from the exit-code
  grammar (`ERR_USER`, `ERR_NO_CREDENTIALS`, `ERR_AUTH_REJECTED`,
  `ERR_NO_SESSION`, `ERR_NOT_FOUND`, `ERR_BACKEND`, `ERR_NETWORK`,
  `ERR_INTEGRITY`, `ERR_NOT_IMPLEMENTED`). `hv systems get` no longer
  double-prints the ambiguous-match error in JSON mode, and `hv session
  start` no longer writes a human candidate table to stderr under `--json`.
- **Breaking (JSON): `--dry-run --json` output is now wrapped in the
  standard success envelope** `{"data":<plan>,"version":"1"}` like every
  other `--json` result, instead of the bare plan object. Scripts reading
  the plan should switch from `.method` to `.data.method`.
- **Fix: `hv session start/end/use` honor `--dry-run`.** Previously the
  flag was ignored: `session end --dry-run` really deleted the session,
  and `start`/`use` created server-side state and rewrote the pinned
  `current_session`. All three now print the planned request and touch
  nothing (`start --dry-run` skips name resolution, since that would
  itself contact the backend). `hv inspect --dry-run` now refuses with a
  clear message instead of creating a real ephemeral session.
- **Fix (MCP): input/window tools reject missing coordinates.** The MCP
  server never enforced the tool input schemas, so `input.click` /
  `input.move` / `input.scroll` / `input.drag` with an omitted
  `display_id`/`x`/`y` silently fired at display 0, (0,0) — a real click
  on a live desktop. Those arguments (plus `window.move` coordinates and
  `window.resize` dimensions, which must now be > 0) are validated in the
  handlers and return a tool-error, matching the CLI's guards.

- **Fix: keyboard chords (Ctrl+V, Ctrl+S, …) now actually work.** `hv input
  key --key v --modifiers ctrl` and the `input.key` MCP tool previously sent
  the modifier and key as separate array elements (`["ctrl","v"]`), which the
  backend presses as a *sequence* — tap Ctrl alone, then type `v` — so chords
  typed a literal character. Both now emit a single `'+'`-joined chord
  (`"ctrl+v"`). Modifier spellings are normalized (`win`/`super`/`cmd` →
  `meta`, `control` → `ctrl`); the `input.key` tool also self-heals a
  split-chord array. `--key` help/examples now show the real X11 keysym names
  (`Return`, `Escape`, `Tab`, `Up`, `F5`, …) instead of the invalid
  `enter`/`esc`.

- `hv screenshot` output overhaul. **Breaking:** with no `--output` it now
  writes the image to a temp file (`hv-screenshot-*.<format>`) and prints
  the path to stdout, instead of streaming raw image bytes to stdout. To
  get raw bytes on stdout (the old default), pass `--output -` (or
  `stdout`). The temp file is named by the actual returned format, and for
  an explicit `--output <path>` the file extension now selects the format
  when `--format` is omitted (`.png`/`.jpg`/`.webp`) — previously the help
  claimed this but it never worked. `--json` is unchanged.
- New input: `hv input drag` (polyline `--point x,y ...`).
- New shell: `hv exec --language/--script/--script-file/--arg` (script mode)
  and `hv spawn` (fire-and-forget, returns PID; command and script modes).
- New file verbs: `hv file stat/append/delete/mkdir/move/copy`.
- New process/window: `hv process get <pid>`; `hv window get`, and
  `window move/resize/minimize/maximize/restore/close`.
- New remote-session auth: `hv desktop login/logout/lock` (drives the remote
  machine's interactive session; distinct from `hv auth`). `login` supports
  `--password-stdin`.
- Errors now forward the backend's `context` discriminator (reason /
  actual_pid / mfa_method) into messages. `ERR_AUTOMATION_NOT_IMPLEMENTED`
  maps to exit 78; `ERR_AUTOMATION_NO_SESSION` (no interactive user on the
  remote box) maps to exit 4 with a distinct message.
- MCP `hv mcp serve` gains the matching tools (input.drag, exec.script,
  spawn, spawn.script, file.stat/append/delete/mkdir/move/copy, process.get,
  window.get/move/resize/minimize/maximize/restore/close, desktop.*).
- `hv auth status` no longer mislabels a server outage as a rejected key. A
  5xx (e.g. a 502 from the console gateway) or a transport failure now reports
  `Status: ✗ unavailable` and exits 6/7 (backend/network) instead of `✗
  rejected` / exit 3, which is reserved for a genuine 401/403. `--json` gains a
  `status: "rejected" | "unavailable"` discriminator on failure.
- Removed cobra's auto-generated `completion` command. It only serves
  interactive shell tab-completion; hv targets AI agents and scripts, which
  never tab-complete (discovery is `hv guide`/`examples`/`capabilities`). The
  hidden `__complete` machinery is untouched.
- `hv guide actions` documents the full action->command map.
- New shell `program` mode: `hv exec --program -- <prog> [args...]` and
  `hv spawn --program -- <prog> [args...]` run the exact argv with no shell
  (the args reach the OS verbatim), fixing the quoting foot-gun in command
  mode for payloads like `python3 -c 'print("x")'`. MCP gains `exec.program`
  and `spawn.program`.
- `hv systems list` gains exact/group filters: `--ip`, `--host`, `--os`
  (linux|windows), `--owner` (uuid or email), `--tag name[:value]`
  (repeatable, AND-combined), plus `--name` for substring search. All
  AND-combine; bad `--os`/`--tag` are rejected locally.
- New `hv system-info` command (+ MCP `system.info`): a live OS/displays/
  active-window snapshot. `hv session start` now prints this snapshot, and
  `hv inspect` surfaces "system info unavailable: <reason>" instead of
  silently dropping it.
- `hv input click/move/drag/scroll/type/key` gain `--if-active-pid <pid>`:
  the backend performs the input only if that PID owns the foreground
  window, else it fails (guards against input landing in the wrong window
  after a focus change). Exposed on the matching MCP `input.*` tools too.
- `hv system-info` / `hv inspect` now show the cursor position (`Mouse:`)
  and the interpreters `exec --language` accepts (`Script languages:`).
  Both were sent by the backend but dropped by the CLI's `SystemInfo`
  struct; the MCP `system.info` tool now returns them as well.
- Fixed `hv system-info` / `hv inspect` showing a blank `User:` on a
  logged-in session. The `UserInfo` struct tagged the name field
  `username`, but the backend sends `name` (plus `domain`, `is_admin`), so
  it decoded to empty. The user name now renders (with `domain\` prefix and
  an `(admin)` marker when present).
- Fixed `hv system-info` / `hv inspect` reporting a phantom display `0`
  with `0x0` bounds. The display list's JSON tags didn't match the backend
  (`id`/`primary`/`width`/`height`/`position`, not
  `display_id`/`is_primary`/`bounds`), so every field decoded to zero and
  `hv screenshot --display 0` failed with
  `ERR_AUTOMATION_DISPLAY_NOT_FOUND`. The list now shows the real display
  id, geometry, primary flag, and a new LABEL column — pass the shown id to
  `--display`.
- Display ids are OS handles, not indexes: `--display` is now required on
  `hv input click/move/scroll/drag` and `hv window move` (read the id from
  `hv system-info`); screenshot/input/window help no longer imply an
  implicit display `0`.
- `hv systems list` now prints the full system UUID instead of an 8-char
  prefix. The prefix was display-only and matched nothing: `hv inspect`
  and `--session` accept a full UUID or a name/host/IP, never a prefix, so
  the table now shows an identifier you can paste straight into them.
- `hv session start` now pins the session it creates as the current
  session (state.yaml), so follow-up commands like `hv system-info` and
  `hv exec` default to it without `--session`. Previously they fell back
  to a stale pinned session and could fail with
  `ERR_AUTOMATION_SESSION_ENDED`. A state-write failure warns but does not
  fail the command (the session is already live server-side).
- Implied-session commands now self-heal a stale pin: when a command using
  the pinned current session gets back "session ended/not found", the dead
  pin is cleared from state.yaml so the next command fails fast with "no
  current session" instead of repeatedly hitting the dead session. An
  explicit `--session <uuid>` that dies never touches the pin.
  `ERR_AUTOMATION_SESSION_ENDED` now maps to exit 4 (no-session) with a
  "start a new one" message, instead of the generic exit 1.
- **Build: Windows and macOS binaries.** `scripts/release.sh` now
  cross-compiles all six targets by default — linux, windows, and darwin,
  each amd64 + arm64. Windows binaries carry an `.exe` suffix and are
  packaged as `.zip` (containing `hv.exe`); linux/darwin remain `.tar.gz`.
  Release mode uploads all six as `product_version` rows (platform
  `WINDOWS`/`MACOS` alongside `LINUX`). Override the matrix with the
  `PLATFORMS` env var.
- **New: DesktopAgent support sessions — `hv support`** (backend
  `/api/automation/support-link*`; API key needs the "Create DesktopAgent
  support links" permission). Consent-based help sessions on an end
  user's machine: `create` mints a one-time link and prints the
  `user_url` to send to the person; `wait <link-uuid> [--timeout 15m]
  [--start-session]` polls until they install the agent and choose what
  to share (status `SHARING`), then opens an automation session on their
  system and pins it as current; `status` / `list` / `revoke` manage
  links. Sessions start view-only — acting requires the person to grant
  control in the agent window.
- **DesktopAgent mode awareness.** Session and capability responses carry
  `system_type` (`SERVER` | `DESKTOP_AGENT`) and, for DA sessions,
  `da_mode` (`VIEW_ONLY` | `CONTROL`). `hv session start` announces the
  mode; `hv capabilities check` shows it plus an "available after control
  is granted" bucket; the bundled capability registry gains a `view_only`
  flag per capability. `hv systems list` accepts
  `--type server|desktop-agent` and passes it as a server-side filter.
- **DesktopAgent error mapping.** `ERR_AUTOMATION_DA_VIEW_ONLY` → exit 3
  with an "ask the person to grant control" message (retrying won't
  help); `ERR_AUTOMATION_DA_SESSION_ENDED` → exit 4, clears a stale
  current-session pin, and says a new support link is needed;
  `ERR_AUTOMATION_DA_NOT_SHARING` → exit 1 pointing at `hv support wait`.
- **New: per-skill install — `hv skill install --skill hyperview|desktopagent`**
  (default `hyperview`; also on `uninstall`). The two skills install
  independently — an AI support agent gets only `desktopagent`, a
  fleet-automation AI only `hyperview`. Claude Code installs land in
  `.claude/skills/<skill>/` from the console's
  `skill.zip?skill=<name>`; marker-based clients (cursor, …) get
  per-skill `<!-- BEGIN <skill>-cli -->` markers so both stubs can
  coexist in one instructions file and uninstall removes only the named
  one.
- **New guidance:** `hv guide support` topic and `hv examples support`
  (create → wait → observe → handle view-only refusals).

- **MCP: a capture comes back as an image block, not as base64 text.** The
  `screenshot` tool, and any tool called with `observe: "window"` or
  `observe: "screen"` (including the standalone `wait` tool), returned the
  console's JSON with `image_b64` inside a text content block — 25-80 KB of
  base64 the model paid for and could not see, because text is text. Such a
  result is now two content blocks: an MCP image block carrying the bytes
  with the mimeType the response's `format` names (`webp` → `image/webp`,
  `png` → `image/png`, `jpeg` → `image/jpeg`), and the same JSON minus
  `image_b64`. Nothing else is dropped — `width`, `height`, `display_id`,
  `byte_size`, `captured_at`, `session_state`, the `wait` outcome and the
  rest of the observation are relayed exactly as the console sent them,
  member order included. An `observe` of `tree`, `text:` or `windows` is
  unchanged: one text block, as before. A `format` this build does not know
  is a tool error rather than a guessed mimeType. An image `observe` from a
  tool now also asks for `webp` when the caller named no format, the default
  `screenshot` already had: the console reads an absent format as PNG, which
  on a 2535x1292 display measured 3.4 MB (4.5 MB base64) against 57 KB for
  the same screen as webp, and the action tools declare no `format`
  parameter to override it with — an explicit `format` on the `wait` tool
  still wins. The CLI is unaffected — `hv screenshot` and `--observe window`
  still write the image where `--output` says, and `--observe screen` still
  takes the console's own default. Guidance: `hv guide mcp`.

- **Behaviour change: commands that take no positional arguments now reject
  them.** 37 runnable commands declared no cobra `Args` validator, so cobra
  accepted any positional and dropped it: `hv screenshot build-7` ran
  against the *current* session and threw `build-7` away, `hv input click
  400 300` clicked wherever `--x`/`--y` pointed, and `hv window list foo`,
  `hv ui tree soffice`, `hv clipboard get text` and `hv session list x` did
  the same. They now fail fast, before anything is sent, with one message —
  `hv screenshot takes no positional arguments (got "build-7"); see 'hv
  screenshot --help'` — on the exit code and error path an unknown flag
  already takes (exit 1; the `--json` error envelope in `--json` mode).
  Scripts that passed an ignored argument fail instead of quietly doing
  something else; drop the argument, or pass it as the flag it was meant to
  be. `hv exec` and `hv spawn` keep their `-- <command> [args...]` form
  unchanged, script mode included, and the commands that already validated
  their arguments keep their own rules and messages — except `hv wait`,
  `hv system-info` and `hv support request-control|release-control`, which
  used cobra's own `NoArgs` and so answered a stray token with `unknown
  command "window:Save" for "hv wait"`; they now give the message above.
  Help text is unchanged.

## v0.2.0

- **Breaking: the `dangerous` capability flag is now `risky`.** The
  backend's `GET /automation/registry` renamed the field with no alias,
  so the bundled registry snapshot follows it. `hv capabilities list
  --json` emits `"risky"` on every entry instead of `"dangerous"` (the
  values are unchanged), and `hv capabilities check --json` and the MCP
  `capabilities.check` tool report `risky_granted` in place of
  `dangerous_granted`. The `hv capabilities list` table header is now
  `RISKY`. Scripts reading the old keys break rather than degrade — the
  old name parses as missing, not as `false`. Semantics are unchanged:
  `risky_granted` is still granted ∩ risky computed from the usable-now
  set, so an approval-gated risky key is never listed there.

## v0.1.0

Initial Linux v1 release.

- Two static binaries: `hv-linux-amd64`, `hv-linux-arm64`.
- Full CLI surface: `hv auth login/status/logout`, `hv systems list/get`,
  `hv session start/list/get/end/use`, `hv exec`, `hv screenshot`,
  `hv input click/move/scroll/type/key`, `hv file get/put/list`,
  `hv window list/focus`, `hv process list`, `hv clipboard get/set`.
- Discovery: `hv guide [topic]`, `hv examples [command]`,
  `hv capabilities list/check`, `hv inspect <system>`.
- MCP: `hv mcp serve` (stdio), `hv mcp install --client=<name>` for
  Claude Code, Cursor, Windsurf, Cline.
- Skill installer: `hv skill install --client=<name>` for Claude Code,
  Cursor, Windsurf, Cline, Aider, Codex, Gemini, and generic stdout.
- Stable JSON envelope (`{"data", "version": "1"}`) and exit-code
  grammar pinned by `--output-schema`.
