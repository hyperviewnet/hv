# MCP

`hv mcp serve` runs `hv` as an MCP server over stdio. Each action the CLI has is an MCP tool backed by the same code: `hv exec` and the `exec` tool send the same request and give the same result. Tool descriptions and the exit-code mapping are the same too; only the transport differs.

- [Install the server into a client](#install-the-server-into-a-client)
- [Credentials](#credentials)
- [Toolsets](#toolsets)
- [How the tools behave](#how-the-tools-behave)
- [Other clients](#other-clients)
- [Cloud assistants](#cloud-assistants)
- [Plugins](#plugins)

## Install the server into a client

```sh
hv mcp install --client=<name>
```

`<name>` is one of `claude-code`, `claude-desktop`, `codex`, `cursor`, `antigravity`, `windsurf`, `cline`. The installer adds a `hyperview` entry to the client's config file and leaves the rest of the file as it was:

| Client | `--scope user` (default) | `--scope project` |
|---|---|---|
| `claude-code` | `~/.claude.json` | `./.mcp.json` |
| `claude-desktop` | macOS: `~/Library/Application Support/Claude/claude_desktop_config.json`<br>Windows: `%APPDATA%\Claude\claude_desktop_config.json`<br>Linux: `~/.config/Claude/claude_desktop_config.json` | not supported |
| `codex` | `~/.codex/config.toml`, or `$CODEX_HOME/config.toml` when `CODEX_HOME` is set | `./.codex/config.toml`, which Codex reads only in a project it trusts |
| `cursor` | `~/.cursor/mcp.json` | `./.cursor/mcp.json` |
| `antigravity` | `~/.gemini/config/mcp_config.json` | not supported |
| `windsurf` | `~/.codeium/windsurf/mcp_config.json` | not supported |
| `cline` | `~/.cline/data/settings/cline_mcp_settings.json` on every system, shared by Cline's IDE extension and its CLI | not supported |

`--print` shows the file it would write and what it would write, and changes nothing. For Claude Desktop, quit and reopen the app afterwards; the HyperView tools appear under the tools icon in the chat box. For Codex, start a new Codex session, then check with `codex mcp list`. For Antigravity CLI, start a new session, then check with `agy mcp list`. A headless run (`agy -p`) refuses MCP tools unless they are allowed: add `"mcp(hyperview/*)"` to `permissions.allow` in `~/.gemini/antigravity-cli/settings.json`.

The entry it writes:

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

Codex keeps its MCP servers as TOML tables in `config.toml`, so for `codex` the same entry is:

```toml
[mcp_servers.hyperview]
command = "/home/you/.local/bin/hv"
args = ["mcp", "serve"]

[mcp_servers.hyperview.env]
HV_CONSOLE_URL = "https://console.hyperview.net"
```

- `command` is the full path of the `hv` you ran `hv mcp install` with, so the client does not need `hv` on its PATH.
- `env` holds `HV_CONSOLE_URL` only when you passed `--console-url` or exported `HV_CONSOLE_URL`, and it differs from the console built into `hv`. Otherwise there is no `env` line (for Codex, no `env` table).
- `--toolsets` on `hv mcp install` is written into `args` (see [Toolsets](#toolsets)). Without it, `args` is `["mcp", "serve"]` and the server starts with `core`, so an existing entry written without `--toolsets` gets `core` on its next launch. `--toolsets all` restores every set.

If the client's config file is not in the shape the installer expects, it writes nothing, prints the entry with a note, and exits 1. Add the entry by hand. For Codex that includes a file that is not valid TOML, and a `hyperview` entry written as an inline table or with dotted keys instead of the `[mcp_servers.hyperview]` tables above. For Codex, running the installer again replaces the whole `hyperview` entry, as `codex mcp add` does, and leaves the rest of `config.toml` as it was: anything added to the entry by hand or by Codex (`tool_timeout_sec`, per-tool approvals under `[mcp_servers.hyperview.tools.*]`) is dropped.

## Credentials

The installer never writes credentials into the client's config. After installing, it prints the next step:

```sh
hv auth login
```

`hv mcp serve` reads credentials the same way the CLI does, each setting on its own: the `--account-uuid` / `--api-key` flags, then the `HV_ACCOUNT_UUID` / `HV_API_KEY` environment variables, then `~/.config/hv/config.yaml`. The config file that `hv auth login` writes works even when the client starts `hv` without your shell environment. For clients that pass your environment through, exporting the two variables works too. [Install](install.md#log-in) has the details.

## Toolsets

The client sends the whole tool list to the model on every request. `--toolsets` offers only the sets you name; the default is `core`, and `--toolsets all` offers every set. A tool outside the chosen sets is not offered and cannot be called.

| Set | Tools |
|---|---|
| `core` | the 29 tools a task normally needs |
| `files` | file append, copy, delete, list, mkdir, move, stat |
| `windows` | window close, get, maximize, minimize, move, resize, restore |
| `scripts` | exec_program, exec_script, spawn_program, spawn_script |
| `processes` | process_list, process_get |
| `desktop` | desktop lock, login, logout, unlock |
| `narration` | the standalone say tool |
| `misc` | inspect, capabilities_list, input_move |
| `hold` | input_mouse_down, input_mouse_up, input_key_down, input_key_up, input_release_all: press and release as separate calls |

```sh
hv mcp serve --toolsets all           # every tool
hv mcp serve --toolsets core,files    # core plus the file tools
hv mcp install --client=cursor --toolsets core,files
```

The second form writes the choice into the client's config:

```json
"args": ["mcp", "serve", "--toolsets", "core,files"]
```

`hv guide mcp` prints the current list for the `hv` you have.

## How the tools behave

- **Same results as the CLI.** Errors map the same way as the CLI's exit codes. A gated capability needs an approval in the same way: see [Permissions and approvals](permissions.md).
- **Images.** A capture (the `screenshot` tool, or an observe of a window or the screen) comes back as an MCP image block, not as base64 inside the text. The JSON beside it still carries `width`, `height`, `display_id`, `byte_size`, `captured_at` and the wait outcome. `screen_show` takes the same picture and also shows it to the person in the chat, in apps that support MCP Apps.
- **Wait and observe.** The action tools take the same wait and observe expressions as the CLI flags, as strings: `wait: "window:Save As"`, `observe: "tree"`, plus `wait_app`, `wait_timeout_ms`, `wait_max_depth` and `observe_max_depth`. The standalone `wait` tool also takes `wait_exact`, `observe_exact`, `settle`, `settle_timeout_ms`, `display_id` and the image format, width and height. `hv guide wait` describes the expressions.
- **Clicking by name.** `input_click` takes `element`, `role`, `app` and `exact` as an alternative to `display_id`, `x` and `y`, as the CLI does.
- **Narration.** An action tool's `say` is the caption text alone; position and sticky are options of the `say` tool.
- **Upgrades.** The `session_ensure` tool checks whether a newer `hv` is available, as `hv session start` does. When it says one is, run the `upgrade` tool (or `hv upgrade`) before anything else.
- **Annotations.** Every tool carries four MCP hints:
  - `readOnlyHint`: the tool only reads.
  - `destructiveHint`: the tool can delete, overwrite or send something. This includes clicking, typing, pressing keys and dragging, because a click can press Delete or Send.
  - `idempotentHint`: calling it again with the same arguments changes nothing more.
  - `openWorldHint`: the tool can reach anything the remote computer can, including the internet. This is true for the tools that run commands and programs, and for clicking, typing, pressing keys and dragging.

  Clients that gate approvals on the hints, such as Claude.ai and Claude Desktop, can auto-approve the 15 read-only core tools instead of asking per call. Some apps, such as Codex, ask before each destructive tool.
- **Shutdown.** On SIGINT or SIGTERM, tool calls in progress finish, then the server exits 0.

## Other clients

Any client that starts an MCP server over stdio can run `hv`. Point it at the `hv` binary with the arguments `mcp serve` (and `--toolsets <list>` for sets other than `core`), and give it credentials through `hv auth login` or the `HV_ACCOUNT_UUID` and `HV_API_KEY` environment variables.

Any client can also use `hv` as a command-line tool: `hv skill install --client=codex` or `--client=antigravity` writes the skill folder to `~/.agents/skills/hyperview/`, which Codex and Antigravity CLI share (one install serves both), and `hv skill install --client=<name>` writes a short description of `hv` into the client's instructions file (`aider`: `CONVENTIONS.md`). See [Quickstart](quickstart.md#6-connect-your-agent).

## Cloud assistants

You do not need `hv` for Claude.ai, Gemini or ChatGPT (ChatGPT on the plans that include custom connectors). The console hosts the same core tools, minus `upgrade`, behind an OAuth MCP endpoint:

1. Add `https://console.hyperview.net/api/mcp` (your console's address followed by `/api/mcp`) to the assistant as a custom connector.
2. Sign in to the console when the assistant asks.
3. On the approval page, choose a connector key or let the console create one, and approve. A new key reaches the systems and folders you own and asks for approval on risky actions.

The Gemini app doesn't pass screenshots to its model, so there it can run commands and read windows but can't see the screen.

Screenshots, UI trees, clipboard and file contents returned by the tools pass through the assistant vendor; creating a connector key is the opt-in to that. **Re-key** on a connector key disconnects every assistant.

## Plugins

Claude Code, Codex and Antigravity CLI can install HyperView as a plugin from this repo: the hyperview skill plus the hosted endpoint above, which you sign in to. It does not install `hv`. See [Install as a plugin](../README.md#install-as-a-plugin). A client that also has an `hv mcp install` entry shows two sets of HyperView tools; keep one.
