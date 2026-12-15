## hv process

List and query processes on a remote system

### Synopsis

List or query processes on the remote system.

```
hv process list --session <uuid> [--name <substr>] [--limit N] [--json]
hv process get --session <uuid> <pid> [--json]
```

Capabilities required: process.read.

```
hv process [flags]
```

### Options

```
  -h, --help   help for process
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
* [hv process get](hv_process_get.md)	 - Query a single process by PID
* [hv process list](hv_process_list.md)	 - List processes

