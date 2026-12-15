## hv file stat

Show metadata for a remote path

```
hv file stat <remote-path> [flags]
```

### Options

```
  -h, --help                 help for stat
      --intent string        free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --no-follow-symlinks   stat the symlink itself, not its target
      --session string       session UUID to target (required; printed by 'hv session start')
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

