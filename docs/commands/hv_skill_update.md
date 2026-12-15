## hv skill update

Refresh installed skill folders that are out of date

### Synopsis

Re-install each managed skill folder whose bundle differs from the one
embedded in this hv, keeping its client and scope, and print the files
that changed. No network: the files come from the binary.
A folder without a .hv-skill.json marker is never touched.

Resolves folders like 'hv skill status': the one --client/--scope/--skill
name, or with --all every folder in ~/.config/hv/skills.yaml — how to
refresh the copies in many projects from one shell. Asks before replacing
anything (--yes to skip; required with --json).

```
hv skill update
hv skill update --all --yes
```

```
hv skill update [--client=<name>] [--scope user|project] [--all] [--yes] [flags]
```

### Options

```
      --all             every folder recorded in ~/.config/hv/skills.yaml
      --client string   AI client whose skill folder to check (default "claude-code")
  -h, --help            help for update
      --scope string    user | project (default: the client's default)
      --skill string    which skill (one of: hyperview, desktopagent) (default "hyperview")
  -y, --yes             skip the confirmation prompt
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

