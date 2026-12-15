## hv session actions

Print the action log of a session this API key opened

### Synopsis

Print the journal of a session: one row per tool call, oldest first,
with the outcome and the error code of anything that failed.

```
hv session actions <session-uuid>
hv session actions --outcome error
hv session actions --all --json
```

The session is the uuid argument or --session &lt;uuid&gt;; with neither, the
command exits 4. Only sessions this API key opened
are readable — another key's session, one a console user started, and an
unknown uuid all exit 5.

Rows page with a keyset cursor: --limit sets the page size (the server
defaults to 200 and caps it at 1000), --all follows the cursor to the end.
--outcome filters the rows fetched. OUTCOME "ok" only means the call was
delivered; RESULT says what it came to ("exit 1", "timed_out"). SUMMARY is
per-action detail, trimmed to the terminal width; --json carries every row
whole.

Read-only: no --say, no --wait/--observe, no intent header.

Server-side: GET /api/automation/session/{uuid}/actions.

```
hv session actions [session-uuid] [flags]
```

### Options

```
      --all              follow next_cursor to the end of the log
  -h, --help             help for actions
      --limit int        rows per page (0 = server default)
      --outcome string   keep only rows with this outcome: ok, error or denied
      --session string   session UUID to read (in place of the uuid argument)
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

* [hv session](hv_session.md)	 - Manage automation sessions

