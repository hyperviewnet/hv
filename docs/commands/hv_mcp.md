## hv mcp

Embedded MCP server and client config installer

### Synopsis

Expose hv to AI clients that speak MCP (Model Context Protocol).

```
hv mcp serve      — run an MCP server over stdio (this binary)
hv mcp install    — write the MCP config snippet for a specific AI client
hv mcp uninstall  — remove the hyperview entry from an AI client config
```

```
hv mcp [flags]
```

### Options

```
  -h, --help   help for mcp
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

* [hv](hv.md)	 - HyperView command-line interface
* [hv mcp install](hv_mcp_install.md)	 - Write the MCP config snippet for the given AI client
* [hv mcp serve](hv_mcp_serve.md)	 - Run the embedded MCP server over stdio
* [hv mcp uninstall](hv_mcp_uninstall.md)	 - Remove the hyperview MCP server entry

