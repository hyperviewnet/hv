## hv session start

Create (or reuse) an automation session against a system

### Synopsis

Create an automation session against the given system. If an open session
for this API key already exists on that system, the backend returns it
with HTTP 200 (Reused=true). Otherwise a new session is created with
HTTP 201.

The session UUID is printed (in --json, at data.session_uuid). There is
no default session: pass --session &lt;uuid&gt; on every follow-up command
for this system.

```
hv session start <uuid> --task "<what the session is for>"
    start by system UUID
hv session start <name-substring> --task "<what the session is for>"
    start by name (single-match required; ambiguous exits 1 *before*
    the POST)
```

--task is required: it states what you are opening the session to do.
It is stored on the session record, so every action in the session is read against it: the
guardian and any human deciding an approval see it beside the calls you
make. One line, in your own words — "Installing the build toolchain for
OPS-4821", not "running commands".

Reusing an open session still needs --task, but keeps the task the session
was opened with, and reviewers judge your calls against that one. When the
two differ, the start says so on stderr (--json: data.task_differs).

--new ends this key's open session on the system — for every agent using
this key there — and opens one with the --task given. Use it when your
task has changed.

With --dry-run, the planned create-session request is printed and nothing
happens: no name resolution (that would itself contact the backend, so the
identifier is shown as given), no session.

```
hv session start <system-uuid-or-name> [flags]
```

### Options

```
  -h, --help          help for start
      --new           end this key's open session on the system (for every agent using the key there) and open one with --task; use it when your task has changed
      --task string   required: what you are opening this session to do, one line — stored on the session, shown to reviewers and to the people who own the system, and read as your stated claim about the work (max 500 chars)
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

