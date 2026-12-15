## hv session

Manage automation sessions

### Synopsis

Create, list, fetch, and end automation sessions.

```
hv session start <system-uuid-or-name> --task "<what the session is for>"
                                         — create or reuse a session
hv session list                          — list this API key's open sessions
hv session get   <session-uuid>          — fetch one session
hv session actions <session-uuid>        — what the session did, action by action
hv session end   <session-uuid>          — close a session
```

Tool-call subcommands (US-007) take --session &lt;uuid&gt;, the uuid
'hv session start' prints; without it they exit 4.

```
hv session [flags]
```

### Options

```
  -h, --help   help for session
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
* [hv session actions](hv_session_actions.md)	 - Print the action log of a session this API key opened
* [hv session end](hv_session_end.md)	 - Close an automation session
* [hv session get](hv_session_get.md)	 - Fetch one session by UUID
* [hv session list](hv_session_list.md)	 - List this API key's open automation sessions
* [hv session start](hv_session_start.md)	 - Create (or reuse) an automation session against a system

