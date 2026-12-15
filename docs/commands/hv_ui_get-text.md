## hv ui get-text

Read an element's text without a screenshot

### Synopsis

Read the text/value of one element — cheap state assertion without
capturing pixels.

```
hv ui get-text --session <uuid> --element-id "<id from ui find>"
hv ui get-text --session <uuid> --focused                     # the focused element
```

Exactly one of --element-id / --focused is required. A password-role
element always reads as the literal "[redacted]".

```
hv ui get-text [flags]
```

### Options

```
      --element-id string   opaque element id from 'hv ui find' / 'hv ui tree'
      --focused             read the currently focused element
  -h, --help                help for get-text
      --intent string       free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --session string      session UUID to target (required; printed by 'hv session start')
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

* [hv ui](hv_ui.md)	 - Find and read on-screen UI elements via the accessibility tree

