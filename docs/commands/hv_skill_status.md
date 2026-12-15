## hv skill status

Check whether installed skill folders match this hv's bundle

### Synopsis

Check installed skill folders against the skill bundle embedded in this
hv (each folder's .hv-skill.json marker against the bundle digest; no
network).

Without --all, checks the folder --client/--scope/--skill resolve to
(default: claude-code, its default scope, hyperview; --client=codex or
--client=antigravity for the folder under .agents/skills the two share). --all
checks every folder 'hv skill install' recorded in
~/.config/hv/skills.yaml, each once.

Each folder reports: up to date, update available, unmanaged (no
.hv-skill.json marker — installed by hand or by an older hv; reinstall to
manage it) or not installed. Exit 0 whatever the verdict; with --check,
exit 1 when any folder is out of date or could not be checked.

```
hv skill status
hv skill status --client=codex
hv skill status --all --check     # CI / scripts
```

```
hv skill status [--client=<name>] [--scope user|project] [--all] [--check] [flags]
```

### Options

```
      --all             every folder recorded in ~/.config/hv/skills.yaml
      --check           exit 1 when any folder is out of date or could not be checked
      --client string   AI client whose skill folder to check (default "claude-code")
  -h, --help            help for status
      --scope string    user | project (default: the client's default)
      --skill string    which skill (one of: hyperview, desktopagent) (default "hyperview")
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

