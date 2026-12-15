## hv mcp serve

Run the embedded MCP server over stdio

### Synopsis

Run hv as an MCP (Model Context Protocol) server speaking the stdio
transport. Every CLI tool-call subcommand (exec, screenshot, input_*,
file_*, window_*, process_list, clipboard_*) is exposed as an MCP tool
named by its subcommand path joined with underscores ('hv systems find'
is systems_find), backed by the same internal/api/Client used by the
CLI — behavior is identical between 'hv exec' and the 'exec' MCP tool.

The server reads credentials from the same chain the CLI does
(flag &gt; env &gt; config file). Standard launch line:

```
hv mcp serve
```

with HV_ACCOUNT_UUID and HV_API_KEY injected by the AI client.

The whole tool list is re-sent to the model on every request, so a client
that only needs part of it can say so:

```
hv mcp serve                          # core: the tools a task normally needs
hv mcp serve --toolsets core,files    # plus the file verbs
hv mcp serve --toolsets all           # every tool
```

The default is core; --toolsets all restores every set. A tool outside the
chosen sets is not offered and cannot be called. Run 'hv guide mcp' for what
each set holds.

Shutdown: when stdin closes, or on SIGINT/SIGTERM, in-flight tool calls are
cancelled (their backend requests are aborted) and each is answered with an
error result before the process exits: 0 when stdin closed, 1 on a signal.

```
hv mcp serve [flags]
```

### Options

```
  -h, --help              help for serve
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

