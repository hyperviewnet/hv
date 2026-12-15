## hv file list

List a remote directory

```
hv file list <remote-path> [flags]
```

### Options

```
  -h, --help             help for list
      --intent string    free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --limit int        max entries (0 = server default)
      --recursive        recurse into subdirectories
      --session string   session UUID to target (required; printed by 'hv session start')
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

* [hv file](hv_file.md)	 - Transfer, inspect, and manage files on a remote system

