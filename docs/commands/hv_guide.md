## hv guide

Show the AI-optimized hv overview

### Synopsis

Topic-based, AI-readable overview of hv. With no argument, prints the
full overview plus the list of available topics. With a topic argument,
prints just that section.

This is distinct from 'hv &lt;cmd&gt; --help' (the per-command flag table):
the guide is hand-curated prose oriented toward an AI agent that needs
to learn the CLI on demand. 'hv help &lt;topic&gt;' prints the same topic.

Topics: overview, auth, sessions, capabilities, approvals, actions, wait,
narration, workflows, provision, admin, support, output, mcp.

With --json, returns {"sections": [...], "topics": [...]} for AI parsing.

```
hv guide [topic] [flags]
```

### Options

```
  -h, --help   help for guide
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

