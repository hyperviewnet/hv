## hv support create

Create a DesktopAgent support link

### Synopsis

Create a one-time DesktopAgent support link.

Prints user_url — send exactly that to the person who asked for help,
with a short explanation of what it does (downloads a temporary support
agent; they choose what to share; they can stop at any time). Never send
a support link to anyone who did not ask for help.

```
hv support create --label "Jane D — ticket #4821"
```

Server-side: POST /api/automation/support-link.

```
hv support create [--label NOTE] [flags]
```

### Options

```
  -h, --help           help for create
      --label string   free-text note identifying the person or ticket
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

* [hv support](hv_support.md)	 - DesktopAgent support links — temporary, consent-based access to a person's desktop

