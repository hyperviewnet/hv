## hv skill install

Install the hv skill into the named AI client

### Synopsis

Install an hv skill into an AI client.

Two skills exist, installed independently — pick the one matching the AI's
job (an AI support agent should get ONLY desktopagent; an AI managing an
org's fleet gets hyperview):

```
hyperview     drive systems the account manages (fleet automation)
desktopagent  help a person on their own machine via support links
```

For Claude Code, this writes the skill bundle embedded in this hv (no
network) to '~/.claude/skills/&lt;skill&gt;/' (user scope, the default: one
copy serves every project, and 'hv session start' keeps it current) or,
with --scope project, to '.claude/skills/&lt;skill&gt;/' for a repo that wants
its own copy (the nearest copy wins). Codex and Antigravity CLI get the same
bundle, byte for byte, in the same folders, which they share:
'~/.agents/skills/&lt;skill&gt;/' (user scope, the default) or
'.agents/skills/&lt;skill&gt;/' (--scope project).
One install serves both (installing for one over the other's copy just
re-tags it), and uninstalling for either removes it for both. Install
and uninstall also remove the stub earlier hv versions wrote into
./AGENTS.md and ~/.codex/AGENTS.md (codex) or ./GEMINI.md and
~/.gemini/GEMINI.md (antigravity; Antigravity CLI still reads them). Because this
creates a new folder under your AI client's config, install asks for
confirmation first (--yes to skip).

For other clients, the skill's discovery stub is inserted between
'&lt;!-- BEGIN &lt;skill&gt;-cli --&gt;' / '&lt;!-- END &lt;skill&gt;-cli --&gt;' markers in the
client's instructions file; content outside the markers is preserved, so
the two skills can coexist when both are wanted.

```
hv skill install --client=claude-code                       # hyperview
hv skill install --client=claude-code --scope project       # ./.claude/skills/
hv skill install --client=claude-code --skill=desktopagent
hv skill install --client=codex                             # ~/.agents/skills/
hv skill install --client=antigravity                       # the same folder
hv skill install --client=cursor --skill=desktopagent       # ./.cursorrules
hv skill install --client=generic                           # print to stdout
hv skill install --client=claude-code --print               # show, don't write
```

```
hv skill install --client=<name> [--scope user|project] [--print] [--yes] [flags]
```

### Options

```
      --client string   target AI client (one of: aider, antigravity, claude-code, cline, codex, cursor, generic, windsurf)
  -h, --help            help for install
      --print           print the would-be contents without modifying anything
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

