## hv file put

Upload a local file to the remote system

```
hv file put <local-path> <remote-path> [flags]
```

### Options

```
      --approval-reason string   with --request-approval: why you need to run this, shown verbatim to whoever decides (max 500 chars)
      --binary                   force binary mode (base64-encoded over the wire)
      --create-parents           create parent directories on the remote if missing
  -h, --help                     help for put
      --intent string            free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --request-approval         if the call is blocked by the approval gate, ask for approval of this exact call — the account's guardian or a person decides (exits 9; re-run the same command once approved)
      --say string               Show this message on the remote screen while performing the action (needs ui.notify; ≤200 chars)
      --say-position string      with --say: screen anchor — top-left|top-center|top-right|bottom-left|bottom-center|bottom-right (default: keep the current one)
      --say-sticky               with --say: leave the message up until something replaces it or 'hv say --session <uuid> --clear' takes it down
      --session string           session UUID to target (required; printed by 'hv session start')
      --text                     transfer in text mode (default for files matching .txt/.md/.json/etc; binary otherwise)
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

