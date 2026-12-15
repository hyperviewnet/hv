## hv clipboard

Read and write the remote clipboard

### Synopsis

Read or write the remote system's clipboard.

```
hv clipboard get --session <uuid>
hv clipboard set --session <uuid> --text "hello world"
echo "hello" | hv clipboard set --session <uuid> --stdin
```

Capabilities required: clipboard.read (get), clipboard.write (set).

```
hv clipboard [flags]
```

### Options

```
  -h, --help   help for clipboard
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
* [hv clipboard get](hv_clipboard_get.md)	 - Read the remote clipboard
* [hv clipboard set](hv_clipboard_set.md)	 - Write the remote clipboard

