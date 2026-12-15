## hv apps list

List launchable applications

### Synopsis

List user-launchable applications discovered on the remote system.

Listed does not guarantee launchable (licensing, GPU, or display constraints
may still block an app). Being absent from the list is a strong signal the
app is not installed. The scan runs fresh on every call — an app installed
mid-session appears on the next call.

Filters (server-side):

```
--filter          case-insensitive substring match on the app name and the
                  launch program's basename
--category        case-insensitive exact match on a freedesktop category
                  (Graphics, Office, ...) — only Linux desktop entries carry
                  categories
--include-hidden  include NoDisplay/Hidden desktop entries (Linux only)
```

Capabilities required: system.apps.

```
hv apps list [flags]
```

### Options

```
      --category string   case-insensitive exact match on a category (mainly Linux)
      --filter string     case-insensitive substring filter on name and program basename
  -h, --help              help for list
      --include-hidden    include NoDisplay/Hidden desktop entries (Linux only)
      --intent string     free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --session string    session UUID to target (required; printed by 'hv session start')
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

* [hv apps](hv_apps.md)	 - Discover launchable applications on a remote system

