## hv desktop

Log in/out and lock the interactive session on a remote system

### Synopsis

Drive the remote machine's interactive (desktop) session.

```
hv desktop login --session <uuid>  --username alice --password-stdin [--domain CORP] [--force]
hv desktop logout --session <uuid> [--force]
hv desktop lock --session <uuid>
hv desktop unlock --session <uuid> --password-stdin
```

unlock clears the lock on the CURRENTLY logged-in user's session after
validating the password — it never switches users and never starts a new
session, so it takes no --username. Use login to start a session from the
login screen (a same-user login also unlocks, kept for back-compat).
Reason user_session_active: that user already has a desktop session of
their own; no second session was started.
On Linux, login only works on HyperView-owned-display boxes; a box where a
display manager (GDM) owns the console rejects login.
login --force (Linux only) logs out another user who is logged in, then logs
in; viewers of that user's session are asked first, so it can take about 45 s.

This is NOT 'hv auth' (which logs the CLI in to the console).

--say "&lt;text&gt;" puts that line on the remote screen while the action runs
(needs ui.notify — 'hv guide narration').

Capabilities required: system.auth.

If the capability policy sets system.auth to Guardian or Human approval,
the call needs approval and exits 9 without running. Re-run it with
--request-approval (plus --approval-reason "&lt;why&gt;") to ask for approval
of this exact operation — the account's guardian or a person decides,
seeing the operation and the user, never the password — then re-run the
command unchanged once it is approved.

```
hv desktop [flags]
```

### Options

```
  -h, --help   help for desktop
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
* [hv desktop lock](hv_desktop_lock.md)	 - Lock the remote interactive session
* [hv desktop login](hv_desktop_login.md)	 - Log a user into the remote interactive session (or unlock it)
* [hv desktop logout](hv_desktop_logout.md)	 - Log the current user out of the remote interactive session
* [hv desktop unlock](hv_desktop_unlock.md)	 - Unlock the locked session of the currently logged-in remote user

