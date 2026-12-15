## hv provision tokens

List the provisioning tokens this API key minted

### Synopsis

List the provisioning tokens this API key minted, newest first, with the
systems each one registered.

```
TOKEN      the token uuid (what revoke, 'hv systems wait --token' and
           'hv systems retire --token' take)
STATUS     PENDING (can still install), EXHAUSTED, EXPIRED or REVOKED
USED       systems registered / --installs
EPHEMERAL  how long a system may stay offline before the console
           retires it ('-' = never)
LAST INSTALL  the newest installer run reported with it:
           "failed packages 3m ago" (the step it stopped at),
           "registered 2h ago", "started 1m ago", or '-'
SYSTEMS    host (uuid prefix) of each system it registered
```

Without --all only tokens that can still install are listed; --all adds
exhausted, expired and revoked ones — what you need to find the systems
of a spent token. No token's secret is ever shown again after the mint.
'hv provision installs --token &lt;uuid&gt;' lists each run with its reason.

Exit codes:

```
0  listed (an empty list included)
```

```
hv provision tokens [--all] [flags]
```

### Options

```
      --all    include exhausted, expired and revoked tokens
  -h, --help   help for tokens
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

* [hv provision](hv_provision.md)	 - Get the HyperView server install command for new VMs

