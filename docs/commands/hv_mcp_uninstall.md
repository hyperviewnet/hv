## hv mcp uninstall

Remove the hyperview MCP server entry

### Synopsis

Remove the hyperview entry from the named client's MCP config.
Other entries are preserved. A missing config file or missing entry is
treated as a no-op (idempotent).

```
hv mcp uninstall --client=<name> [--scope user|project] [flags]
```

### Options

```
      --client string   target AI client (one of: antigravity, claude-code, claude-desktop, cline, codex, cursor, windsurf)
  -h, --help            help for uninstall
      --scope string    config scope: user | project (default "user")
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

