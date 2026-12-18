# Auth & sessions

## Authentication

`hv` talks to a HyperView **console** using credentials that are an
`(account_uuid, api_key)` pair scoped to an account. They resolve flag → env
(`HV_ACCOUNT_UUID` / `HV_API_KEY`) → config file; the console URL comes from
`--console-url` / `HV_CONSOLE_URL`. The CLI exchanges the credentials for a
short-lived JWT per run automatically — you don't manage tokens.

`hv auth login` validates the credentials and caches the JWT. It prompts
interactively when the env vars are unset (and saves `~/.config/hv/config.yaml`).
There is **no separate login state**: with `HV_ACCOUNT_UUID` and `HV_API_KEY`
set, every command works without ever running `hv auth login`.

```sh
hv auth status   # confirm credentials, their source, console, and account
hv auth login    # if no credentials are configured
```

If `hv auth status` shows you're not authenticated, stop and ask the user to run
`hv auth login` (it needs an account UUID + API key from the console's Automation
page).

## The session model

A **session** is an open control channel to one **system**. Observe/control commands
(`screenshot`, `input`, `exec`, `file`, `window`, …) all operate on a session.

Lifecycle:

```sh
hv session start <system-uuid-or-name> --task "<what you are here to do>" --json
# -> .data.session_uuid; the human output prints it too
hv screenshot --session <uuid> --output a.png   # every command names the session
hv session end <session-uuid>                    # close it
```

- There is **no default session**. Every observe/control command takes
  `--session <uuid>`; without it the command exits 4 (`ERR_NO_SESSION`).
- Write the literal uuid on each command: in most agent harnesses a shell
  variable does not survive from one tool call to the next.
- Several systems means several sessions, one uuid per system — keep track of
  which is which.
- Lost the uuid? `hv session start <system> --task "…"` again returns the session already
  open on that system for this key.
- A reused session keeps its first task, and keeps working when your task
  changes. `hv session start <system> --task "…" --new` ends that session and
  opens a fresh one.
- If a session has ended, the next command that names it exits 4
  (`ERR_AUTOMATION_SESSION_ENDED`) — run `hv session start` again and use the
  new uuid.
- When the policy gates `session.open`, *opening* a session can itself need
  approval: the start exits **9** naming `session.open`, and prints the exact
  `hv approvals request` to run — with the resolved system UUID already filled
  in, and your `--task` carried over as `--intent` so the reviewer sees what
  you are there to do without you restating it. Run what it prints, wait,
  then start again.
  Approvals survive session death — they belong to your key + the system.
- `hv session list` shows what's open; `hv session get <uuid>` shows one in detail.
- **Close sessions you opened** with `hv session end` when the task is done.

## Scope & capabilities

A key may be restricted to specific systems, and an account policy grants or denies
capabilities (e.g. shell exec, file write, the `ui.read` accessibility-tree reads)
per key. The console decides when a call is made; there is nothing to check first.
A refusal exiting 3 means the capability is not granted for this key — report it
to the user; do not retry or look for another way to the same effect. Exit 9
means it needs an approval: see `hv guide approvals`.

`hv capabilities check --session <uuid>` reports what a session may do, for
answering the user or reading a refusal.

## Output for scripting

Most commands accept `--json`, which emits a structured envelope (e.g. `exec` returns
`stdout`, `stderr`, `exit_code`). Use it when you need to branch on results; use the
default text output when you just need to read something.
