## hv upgrade

Install the console's recommended hv over this one

### Synopsis

Replace this hv with the version the console recommends for this OS and
architecture, then refresh every skill folder hv installed (the new
binary carries the new skill bundle). No credentials needed: it asks the
console's public version endpoint and downloads the public artifact.

```
hv upgrade            # download, verify sha256, replace, refresh skills
hv upgrade --check    # say whether hv is current; nothing is downloaded
```

The binary replaced is the running one, symlinks resolved. Its directory
must be writable: for a root-owned install, rerun with sudo or use the
install command printed. hv never escalates privileges itself.

Exit codes:

```
 0  upgraded, or already the recommended version (--check: current)
 1  --check: an update is available; or the binary's directory is not writable
 7  the console or the download could not be reached
 8  checksum mismatch, bad archive, or the new binary reports another version
10  --check: this hv is disabled or unknown on the console
78  no recommended hv for this OS/architecture on the console
```

```
hv upgrade [--check] [flags]
```

### Options

```
      --check   report whether this hv is current; download nothing (exit 0 current, 1 update available, 10 upgrade required)
  -h, --help    help for upgrade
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

