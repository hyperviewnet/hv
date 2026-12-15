## hv support wait

Block until the person starts sharing, then print the system UUID

### Synopsis

Poll a support link until it reaches SHARING — the moment the person has
installed the DesktopAgent and chosen what to share.

On SHARING, prints the link (including system_uuid and connect_url). With
--start-session, also opens an automation session on that system and prints
its uuid (in --json, at data.session.session_uuid); pass --session &lt;uuid&gt;
on every tool command for that system. --task states
what the session is for; without it the session is opened with "Support
session for &lt;system&gt; via support link &lt;link uuid&gt;".

```
hv support wait <link-uuid> --start-session
hv screenshot --session <uuid> --output screen.png
```

Exits non-zero if the link expires, is revoked, or ends before sharing
starts. The poll interval is 2s, matching the console's Remote support page.

Server-side: GET /api/automation/support-link/{uuid} (poll), then
POST /api/automation/session with --start-session.

```
hv support wait <link-uuid> [--timeout 15m] [--start-session [--task <text>]] [flags]
```

### Options

```
  -h, --help               help for wait
      --start-session      open an automation session on the shared system and print its uuid
      --task string        with --start-session: what the session is for, one line, max 500 chars (default "Support session for <system> via support link <link uuid>")
      --timeout duration   give up after this long (default 15m0s)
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

* [hv support](hv_support.md)	 - DesktopAgent support links — temporary, consent-based access to a person's desktop

