# Quickstart

From a new account to an agent taking screenshots of another computer. Two computers are involved:

- **the agent's computer**: where your agent (Claude Code, Cursor, …) and `hv` run;
- **the computer the agent will use**: the one it looks at and controls. It runs the HyperView Server.

## 1. Sign up

[Sign up](https://console.hyperview.net/register). The trial is free, 10 hours over 7 days, no card.

## 2. Install the HyperView Server

On the computer the agent will use, install the HyperView Server. The console's Installation page gives you the command for Windows or Linux. Once it is installed, the computer appears in the console as a system.

## 3. Create an API key

In the console, under AI Agents, create an API key. Pick the built-in **Approval for risky** policy, and save the secret: it is shown once.

The policy decides, for each capability (screenshot, click, type, run a command, write a file, …), whether the key may use it freely, needs an approval first, or may not use it at all. [Permissions and approvals](permissions.md) explains the four answers.

Give the key only the permissions `hv` needs: **Use automation**, plus **Create DesktopAgent support links** if you will use `hv support`.

## 4. Install hv and log in

On the agent's computer:

```sh
curl -fsSL https://console.hyperview.net/api/automation/cli/install.sh | sh     # Linux, macOS
```

```powershell
irm https://console.hyperview.net/api/automation/cli/install.ps1 | iex          # Windows
```

Then log in. The console shows this command with your account UUID filled in; it asks for the API key:

```sh
hv auth login --account-uuid <your account UUID>
hv auth status
```

[Install](install.md) covers the Releases archives, the PATH note, and using environment variables instead of `hv auth login`.

## 5. Take the first screenshot

```sh
hv systems list
hv session start <system name> --task "Trying hv for the first time"
hv screenshot --session <uuid> --display 0 --output shot.png
```

What each step does:

- `hv systems list` lists the systems your key can reach. Filter with `--name`, `--os`, `--ip`, `--host`, `--owner` or `--tag`; `hv inspect <system>` shows one in detail.
- `hv session start` opens a session on the system and prints its uuid and a snapshot of the system, including its display ids. There is no default session: pass `--session <uuid>` with that uuid on every later command, or the command exits 4. Run `hv session start` again if you lose the uuid; it returns the session already open on that system. `--task` is required: one line saying what the session is for. It is stored on the session, so the Guardian and anyone deciding an approval read what the session is for beside every action it makes.
- `hv screenshot` captures one display. Display ids are the operating system's own handles, not a count from zero: read them from the `hv session start` output or `hv system-info`. On a computer with one display you can leave `--display` out; with several, the command answers with an error that lists the ids.

Every screenshot also reports the desktop's state: `logged_in`, `locked`, `logged_out` or `unknown`. A black image from a locked desktop says `locked`; run `hv desktop unlock` to clear the lock. On Windows, a UAC consent prompt also reads `locked`, but the screenshot captures it: click its **Yes** with `hv input click`; do not run `hv desktop unlock`. See `hv guide admin`.

A few more commands to try on the same session:

```sh
hv exec --session <uuid> --json -- hostname             # run a command; --json returns stdout, stderr and exit_code
hv ui find --session <uuid> --name Save --role button   # find a control by name through the accessibility tree
hv input click --session <uuid> --element Save          # click it
hv session actions <uuid>                               # every call the session made, oldest first
```

`--dry-run` on any command that changes something prints the request it would send, without sending it.

## 6. Connect your agent

```sh
hv skill install --client=claude-code --yes    # Claude Code: the skill
hv skill install --client=codex --yes          # Codex and Antigravity CLI: the skill (one shared folder)
hv mcp install --client=cursor                  # Cursor, Windsurf, Cline: the MCP server
```

- **Claude Code.** `hv skill install` writes the skill folder (`SKILL.md`, references, templates) to `~/.claude/skills/hyperview/` from the copy built into `hv`; no download. Without `--yes` it asks first. `--scope project` writes `.claude/skills/hyperview/` into the current repo instead. `hv session start` rewrites the folder whenever it differs from the copy in the running `hv`, so the skill stays in step with the binary.
- **Codex.** `hv skill install --client=codex` writes the same skill folder to `~/.agents/skills/hyperview/` (`--scope project`: `.agents/skills/hyperview/`), and `hv session start` keeps it current the same way. It also removes the `hyperview-cli` section earlier `hv` versions wrote into `./AGENTS.md` and `~/.codex/AGENTS.md`. Codex runs shell commands in a sandbox with network access off by default, and `hv` needs the network. To let `hv`, and only `hv`, reach it, add the line `prefix_rule(pattern=["hv"], decision="allow")` to `~/.codex/rules/default.rules` (`$CODEX_HOME/rules/default.rules` when `CODEX_HOME` is set; create the file if it is missing), then start a new Codex session. To use `hv` as an MCP server in Codex instead, run `hv mcp install --client=codex`; the MCP server needs no sandbox setting.
- **Antigravity CLI.** `hv skill install --client=antigravity` writes `~/.agents/skills/hyperview/`, the folder Codex also reads (`--scope project`: `.agents/skills/hyperview/`). One install serves both clients, and uninstalling for either removes it for both. It also removes the `hyperview-cli` section earlier `hv` versions wrote into `./GEMINI.md` and `~/.gemini/GEMINI.md`, which Antigravity CLI still reads. Check with `/skills` inside `agy`. Antigravity CLI asks before it runs `hv`; a headless run (`agy -p`) refuses unless `hv` is allowed: add `"command(hv)"` to `permissions.allow` in `~/.gemini/antigravity-cli/settings.json`. To use `hv` as an MCP server in Antigravity CLI instead, run `hv mcp install --client=antigravity`.
- **Aider** (and Cursor, Windsurf, Cline, if you prefer instructions to MCP). `hv skill install --client=<name>` adds a short description of `hv` to the client's instructions file: `CONVENTIONS.md`, `.cursorrules`, `.windsurfrules`, `.clinerules`. The text sits between `<!-- BEGIN hyperview-cli -->` and `<!-- END hyperview-cli -->` markers, so running it again updates it in place and `hv skill uninstall` removes only that part.
- **MCP clients.** `hv mcp install --client=<name>` adds a `hyperview` server to the client's config. See [MCP](mcp.md).

Then ask your agent: "Take a screenshot of <system name>."

## 7. The first approval

With the **Approval for risky** policy, the first risky command stops and asks. It exits with code 9 and names the capability it needs.

Run the same command again with `--request-approval`. With the **Approval for risky** policy, the account's Guardian reviews the request and usually answers within seconds. When the Guardian is off, or passes the request on, it waits for a person, under Approvals in the console and by email. `hv` prints which:

```sh
hv exec --session <uuid> -- ./build.sh               # exits 9: needs approval
hv exec --session <uuid> --request-approval \
    --approval-reason "Building the release for OPS-4821" -- ./build.sh
hv approvals wait <approval-uuid>                    # blocks until the Guardian or a person decides
hv exec --session <uuid> -- ./build.sh               # the same command again: it runs
```

`--request-approval` also exits 9: it asks, it does not run the command. Once the request is approved, run the same command again and it goes through. Change one character of the command and it is a new request.

`hv approvals wait` exits 0 when approved, 3 when denied or revoked, and 1 when the request expired or your `--timeout` ran out. A denial is a decision: the agent should report it and stop, not look for another way to do the same thing.

[Permissions and approvals](permissions.md) has the rest: what the approver can grant, blanket requests, and the action log.

## 8. Finish

```sh
hv session end <session-uuid>
```

`hv session list` shows the sessions still open. `hv guide` prints the overview written for agents; `hv guide <topic>` prints one section of it ([all topics](guide/)).
