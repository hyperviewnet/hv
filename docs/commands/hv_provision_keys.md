## hv provision keys

List the installation keys this API key may use

### Synopsis

List the installation keys this API key may use, ordered by name. By
default only keys in scope are listed; --all adds the rest.

IN SCOPE = systems installed with that key will be reachable by this API
key; without --all every row reads yes. "no" means you would install a
system you cannot see: use a key you own, or ask an admin to add a
folders rule covering that folder to your API key.

LAST INSTALL = the newest installer run reported with the key or a token
minted for it: "failed packages 3m ago" (the step it stopped at),
"registered 2h ago", "started 1m ago", or "-" for none in 30 days.
'hv provision installs --key &lt;name|uuid&gt;' lists every run with its reason.

Exit codes:

```
0  at least one key listed
5  no key is available to this API key, or none in scope without --all
   (the message counts the out-of-scope ones)
```

```
hv provision keys [--all] [flags]
```

### Options

```
      --all    include keys whose systems this API key could not reach
  -h, --help   help for keys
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

