## hv mcp install

Write the MCP config snippet for the given AI client

### Synopsis

Install a hyperview MCP server entry into the named AI client's
config file. Supported clients: claude-code, claude-desktop, codex,
cursor, antigravity, windsurf, cline.

```
hv mcp install --client=claude-code               # user scope (default)
hv mcp install --client=claude-desktop            # then restart the app
hv mcp install --client=codex                     # ~/.codex/config.toml
hv mcp install --client=antigravity               # ~/.gemini/config/mcp_config.json
hv mcp install --client=cursor --scope project    # ./.cursor/mcp.json
hv mcp install --client=cursor --print            # show, don't write
hv mcp install --client=cursor --toolsets all     # every tool, not just core
```

--toolsets is written into the launch args in the config, so the client
starts hv with exactly the sets you chose ('hv guide mcp' lists them).
Without it the launch line is plain 'hv mcp serve', which offers core, the
default; --toolsets all restores every set. An existing config written
without --toolsets gets core on its next launch.

Running install again replaces the hyperview entry. For codex that is the
whole entry, as 'codex mcp add' does: anything added to it by hand or by
Codex (tool_timeout_sec, per-tool approvals under
[mcp_servers.hyperview.tools.*]) is dropped.

The installer never writes credentials into the config file. After
install it prints the next step: run 'hv auth login', which the server
reads even when the client launches hv without your shell environment.
If the existing config file's format has drifted from what the installer
expects, --print mode is used as a safe fallback and a clear message is
shown.

```
hv mcp install --client=<name> [--scope user|project] [--print] [flags]
```

### Options

```
      --client string     target AI client (one of: antigravity, claude-code, claude-desktop, cline, codex, cursor, windsurf)
  -h, --help              help for install
      --print             print the would-be config without modifying any file
      --scope string      config scope: user | project (default "user")
      --toolsets string   comma-separated tool sets to offer: core, desktop, files, hold, misc, narration, processes, scripts, windows — or all for every set (default core) (default "core")
```

### Options inherited from parent commands

```
      --account-uuid string    HyperView account UUID (overrides HV_ACCOUNT_UUID env and config file)
      --api-key string         HyperView API key (overrides HV_API_KEY env and config file)
      --console-url string     HyperView console origin (overrides HV_CONSOLE_URL env and config file; default https://console.hyperview.net)
      --dry-run                for write commands: print the planned request and exit 0 (no network call)
      --json                   machine-readable JSON output
      --output-schema string   pin the --json output schema version (current: 1) (default "1")
      --verbose                verbose request logging (credentials always redacted)
```

### SEE ALSO

* [hv mcp](hv_mcp.md)	 - Embedded MCP server and client config installer

