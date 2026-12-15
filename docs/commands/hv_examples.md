## hv examples

Show curated example invocations

### Synopsis

Print curated example invocations. With no argument, show the
high-value cross-command examples. With a command argument (exec,
screenshot, input, file, capabilities, inspect, ...), show examples
for just that command.

```
hv examples [command] [flags]
```

### Options

```
  -h, --help   help for examples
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

