## hv inspect

Probe a system: OS, displays, active window, capabilities

### Synopsis

Read-only meta-discovery: OS + version, displays, foreground window,
currently-logged-in user, and the resolved capability list for the
target system. The AI's "ground yourself before acting" call.

If --session is supplied, that session is used; it must be active and
belong to the inspected system, or inspect exits 1 without probing.
Without --session, inspect creates a temporary session, runs the probes,
and ends it on exit.

Capabilities required: system.info (the rest degrade gracefully when
missing).

```
hv inspect <system-uuid-or-name> [flags]
```

### Options

```
  -h, --help             help for inspect
      --session string   session UUID to probe with (optional; without it a temporary session is created and ended)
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

