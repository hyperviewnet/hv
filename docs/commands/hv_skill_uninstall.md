## hv skill uninstall

Remove the hv skill from the AI client

### Synopsis

Remove an hv skill (--skill hyperview | desktopagent).

For Claude Code, this deletes the '~/.claude/skills/&lt;skill&gt;/' folder
(user scope, the default) or '.claude/skills/&lt;skill&gt;/' (--scope
project), after confirmation (use --yes to skip the prompt). For Codex
and Antigravity CLI, the same with '~/.agents/skills/&lt;skill&gt;/' or
'.agents/skills/&lt;skill&gt;/'. The two clients share that folder, so
uninstalling for either removes it for both. It also removes the stub
earlier hv versions wrote into ./AGENTS.md and ~/.codex/AGENTS.md (codex)
or ./GEMINI.md and ~/.gemini/GEMINI.md (antigravity).

For other clients, that skill's marker-delimited stub is stripped from
the client's instructions file; all other content — including the other
skill's stub, if present — is preserved. A missing file or missing
markers is a no-op.

```
hv skill uninstall --client=<name> [--scope user|project] [--yes] [flags]
```

### Options

```
      --client string   target AI client (one of: aider, antigravity, claude-code, cline, codex, cursor, generic, windsurf)
  -h, --help            help for uninstall
      --scope string    config scope: user | project (default: user for claude-code, codex and antigravity, project for the rest)
      --skill string    which skill (one of: hyperview, desktopagent) (default "hyperview")
  -y, --yes             skip the confirmation prompt (required for non-interactive use)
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

* [hv skill](hv_skill.md)	 - Install the HyperView skill into AI client instructions/skills

