# hv — the HyperView CLI and MCP server

HyperView lets AI agents like Claude Code work on a different computer — Windows, Mac, or Linux — and controls what they're allowed to do there.

https://github.com/user-attachments/assets/8ba6f58a-76cb-44b7-bbe3-6cbe604de9fc

*Claude Code on a Linux laptop tests its own build on a Windows VM. HyperView's Guardian, a second AI, approves the routine steps and hands the launch of a new program to a person. 1 min 43 s, narrated.* More at [hyperview.net/ai](https://hyperview.net/ai).

## What it does

Most agent tools drive the computer the agent runs on. HyperView lets an agent use any computer you've installed the HyperView Server on: a Windows VM, a Mac in another office, a Linux box in the lab. The agent asks, HyperView decides, and only then does the action run on the computer you chose.

Each capability an agent could use (take a screenshot, click, type, run a command, write a file, …) gets one of four answers for a given API key:

- **Allowed** runs without a check.
- **Guardian** is reviewed by a second AI from a different company.
- **Human approval** waits for a person, in the console or by email.
- **Denied** never runs.

Access rules decide which computers a key can reach. Every action is logged with the agent's stated reason. The agent can't change the rules, and it can't talk to the reviewer.

`hv` is the command-line tool the agent uses. It talks to the HyperView console, which talks to the computer. The same binary is an MCP server (`hv mcp serve`).

**Works with:** Claude Code, Codex, Antigravity CLI, Cursor, Windsurf and Cline through MCP or a skill; Aider through an instructions file. The computer the agent uses can run Windows, macOS or Linux. `hv` itself runs on Linux, macOS and Windows.

## Install as a plugin

The HyperView plugin holds the hyperview skill and a connection to `console.hyperview.net` that you sign in to. It does not install `hv`. If `hv` is already installed and signed in, the agent uses that instead.

Claude Code 2.1.275 or later:

```
/plugin install hyperview --marketplace hyperviewnet/hv
```

Older Claude Code:

```sh
claude plugin marketplace add hyperviewnet/hv
claude plugin install hyperview@hyperview
```

In Claude Code, sign in from `/mcp`.

Codex:

```sh
codex plugin marketplace add hyperviewnet/hv
codex plugin add hyperview@hyperview
codex mcp login hyperview
```

Antigravity CLI:

```sh
agy plugin install https://github.com/hyperviewnet/hv
```

Then sign in from `/plugin` > hyperview > Sign in.

Cursor: use `hv mcp install --client=cursor` (below).

If you already ran `hv mcp install` for the same client, it now has two sets of HyperView tools. Keep one: remove the plugin or the `hyperview` entry `hv mcp install` wrote.

## Install hv

On the computer where your agent runs (your laptop, a dev VM, a CI runner), not on the computer the agent will use.

Linux and macOS:

```sh
curl -fsSL https://console.hyperview.net/api/automation/cli/install.sh | sh
```

Windows (PowerShell):

```powershell
irm https://console.hyperview.net/api/automation/cli/install.ps1 | iex
```

Or download an archive from [Releases](https://github.com/hyperviewnet/hv/releases), check it against `checksums.txt`, and put `hv` on your PATH. Binaries from Releases talk to `console.hyperview.net` unless you set `HV_CONSOLE_URL`.

## The first five minutes

1. [Sign up](https://console.hyperview.net/register). The trial is free, 10 hours over 7 days, no card.
2. Install the HyperView Server on the computer the agent will use. The console's Installation page gives you the command for Windows or Linux.
3. In the console, under AI Agents, create an API key. Pick the built-in **Approval for risky** policy, and save the secret: it's shown once.
4. Log the CLI in. The console shows this command with your account UUID filled in:

   ```sh
   hv auth login --account-uuid <your account UUID>
   ```

5. Take the first screenshot of the other computer:

   ```sh
   hv systems list
   hv session start <system name> --task "Trying hv for the first time"
   hv screenshot --session <uuid> --output shot.png
   ```

6. Connect your agent:

   ```sh
   hv skill install --client=claude-code --yes    # Claude Code: the skill
   hv skill install --client=codex --yes          # Codex and Antigravity CLI: the skill
   hv mcp install --client=cursor                  # Cursor, Windsurf, Cline: the MCP server
   ```

   Then ask it: "Take a screenshot of <system name>."

The first risky command stops and asks. Run it with `--request-approval` and the exact command appears under Approvals in the console and in your email; approve it, run the same command again, and it goes through. Change one character of the command and it's a new request.

## What hv can do

| Command group | What it does |
|---|---|
| `screenshot`, `wait` | Capture the screen; wait for a window, element or text before acting |
| `input` | Click, type, press keys, scroll, drag. Click a control by its accessibility name |
| `ui` | Find and read on-screen elements through the accessibility tree |
| `exec`, `spawn` | Run a command, program or script; launch a process and return |
| `file` | Put, get, list, copy, move, delete files |
| `window`, `process`, `apps` | List and control windows and processes; find launchable apps |
| `clipboard`, `desktop`, `say` | Read and write the clipboard; log in, lock, unlock; show a note on the remote screen |
| `session`, `systems`, `system-info` | Open sessions, list systems, read displays and state |
| `approvals`, `capabilities` | Ask for and wait on human approval; see what a key may do |
| `mcp`, `skill` | Run the MCP server; install the client config or the skill |
| `guide`, `examples` | Documentation written for agents, built into the binary |

`hv guide` prints the overview an agent needs; `hv guide <topic>` prints one section. Every command has `--json` for machine-readable output and `--dry-run` to show the request without sending it.

## MCP

`hv mcp serve` exposes the same actions as MCP tools over stdio. `hv mcp install --client=<claude-code|codex|antigravity|cursor|windsurf|cline>` writes the entry below into the client's config; `--toolsets core` keeps the tool list short. The server reads credentials the same way the CLI does: from `hv auth login`'s config file, or from `HV_ACCOUNT_UUID` and `HV_API_KEY` in the environment. The installer never writes the key into the config file.

```json
{
  "mcpServers": {
    "hyperview": {
      "command": "/home/you/.local/bin/hv",
      "args": ["mcp", "serve"],
      "env": { "HV_CONSOLE_URL": "https://console.hyperview.net" }
    }
  }
}
```

## Docs

- [Install](docs/install.md) · [Quickstart](docs/quickstart.md) · [MCP](docs/mcp.md) · [Permissions and approvals](docs/permissions.md)
- [Guide topics](docs/guide/) (what `hv guide` prints) · [Command reference](docs/commands/)
- The skill files for Claude Code are in [skills/hyperview](skills/hyperview). `hv skill install` writes the same files from the copy built into hv.
- Product: [how the permission check works](https://hyperview.net/ai) · [security](https://hyperview.net/security) · [pricing](https://hyperview.net/pricing)

## About this repo

The source for `hv` is not public. This repo holds the releases, the docs and the skill files, and it's where to [report a problem](https://github.com/hyperviewnet/hv/issues). Files in this repo are under the MIT licence. The binaries in Releases are provided under the [HyperView terms](https://hyperview.net/terms).
