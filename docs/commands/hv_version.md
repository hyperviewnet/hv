## hv version

Print version information

### Synopsis

Print the hv binary version, commit, build date, and JSON output schema version.

With --json, returns a stable envelope suitable for scripts:

```
{"data": {"version": "...", "commit": "...", "build_date": "...", "output_schema": "1"}, "version": "1"}
```

```
hv version [flags]
```

### Options

```
  -h, --help   help for version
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

