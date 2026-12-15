## hv skill

Install the HyperView skill into AI client instructions/skills

### Synopsis

Install the HyperView skill so your AI client can drive systems with hv.

```
hv skill install --client=<name> [--scope user|project] [--print] [--yes]
hv skill uninstall --client=<name> [--scope user|project] [--yes]
hv skill status [--all] [--check]     # is the installed folder current?
hv skill update [--all] [--yes]       # refresh out-of-date folders
```

Claude Code, Codex and Antigravity CLI install a skill folder (SKILL.md +
references + templates): Claude Code at '~/.claude/skills/hyperview/',
Codex and Antigravity CLI at '~/.agents/skills/hyperview/' (--scope project
for a per-repo '.claude/skills/hyperview/' or '.agents/skills/hyperview/'),
written from the bundle embedded in this hv: no network, and the skill
always matches the binary. Codex and Antigravity CLI use the same folders: one
install serves both, and uninstalling for either removes it for both. Install asks for confirmation first (--yes to skip). The
folder carries a .hv-skill.json marker naming the bundle digest, and
every install is recorded in ~/.config/hv/skills.yaml so 'update --all'
reaches them all. 'hv session start' rewrites each client's nearest
managed copy whenever it differs from this hv's bundle, and 'hv upgrade'
refreshes every recorded folder (HV_SKILL_AUTOUPDATE=0 or
skill_autoupdate: false in config.yaml: off).

Other clients get the canonical 'what is hv?' stub written into their
instructions file: cursor (.cursorrules), windsurf (.windsurfrules),
cline (.clinerules), aider (CONVENTIONS.md), generic (prints to
stdout). The stub is bracketed by
'&lt;!-- BEGIN hyperview-cli --&gt;' / '&lt;!-- END hyperview-cli --&gt;' markers, so
re-running install updates it in place and uninstall removes only that
section, preserving the rest of the file.

```
hv skill [flags]
```

### Options

```
  -h, --help   help for skill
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
* [hv skill install](hv_skill_install.md)	 - Install the hv skill into the named AI client
* [hv skill status](hv_skill_status.md)	 - Check whether installed skill folders match this hv's bundle
* [hv skill uninstall](hv_skill_uninstall.md)	 - Remove the hv skill from the AI client
* [hv skill update](hv_skill_update.md)	 - Refresh installed skill folders that are out of date

