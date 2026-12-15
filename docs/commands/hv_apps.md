## hv apps

Discover launchable applications on a remote system

### Synopsis

Discover the applications a user could launch on the remote system.

```
hv apps list --session <uuid> [--filter <substr>] [--category <name>] [--include-hidden] [--json]
```

The source is the OS desktop/launcher registry (freedesktop .desktop entries
on Linux; Start Menu, App Paths registry, and AppX packages on Windows) — not
the package manager — so the list contains only things a human could launch,
each with a ready-to-use launch command.

Every entry carries launch.spawn_argv, usable verbatim in program mode:

```
hv apps list --session <uuid> --filter draw --json          # find a drawing app
hv spawn --session <uuid> --program -- <spawn_argv...>  # launch it (no shell, no guessing)
```

Capabilities required: system.apps.

```
hv apps [flags]
```

### Options

```
  -h, --help   help for apps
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
* [hv apps list](hv_apps_list.md)	 - List launchable applications

