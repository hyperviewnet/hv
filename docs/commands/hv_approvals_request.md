## hv approvals request

Ask for approval of capabilities this API key cannot use yet on a system

### Synopsis

Ask for approval of one or more gated capabilities on a system. The
account's guardian or a person decides, depending on how the account is
set up (Guardian or Human approval); the output says which.

Approvals are scoped to (API key, system), not to a session: the grant
survives the session that triggered it, so a session that idles out while
you wait costs nothing — reopen it and retry. No session is needed to ask.

Every code must appear in the key's approval-required set for that system
— see the "Requires approval" line of 'hv capabilities check'. Asking for
something already usable (or not granted at all) is rejected as a caller
error. 'session.open' is requestable here too: when the account gates it,
opening a session on a system you have none on needs approval first.

```
hv approvals request --system buildbox shell.exec file.write \
    --reason "Installing the build toolchain for ticket OPS-4821"
hv approvals request --system buildbox session.open \
    --reason "Starting the nightly QA run on buildbox"
```

This command builds BLANKET requests: approving one grants every call of
those capabilities until the grant expires. For a specific command, prefer
--request-approval on the command itself ('hv exec … --request-approval')
— the approver then reads your real command line and approves exactly it,
which is both likelier to be granted and narrower if it is. A hand-typed
payload that differs by one field from the eventual call produces a grant
that never matches, so there is deliberately no way to author one here.

Name the system with --system, or pass --session &lt;uuid&gt; to use that
session's system; with neither, the command exits 4. --system wins when
both are given.

One request may be open per (API key, system) at a time, so batch every
capability you expect to need into a single call.

--reason is shown verbatim to whoever reviews the request, the account's
guardian or a person. Write it for them: what you are about to do and why,
not which API you are calling. A vague reason gets denied.

--intent is the same free-text note the action commands take, and it
rides this request too: it is recorded on the approval row, so the note
the reviewer reads is the one your calls carry. Where --reason argues for
the grant, --intent states what you are doing — both are read as your own
claim, so keep them consistent.

With --wait, block until the decision and exit on the verdict (see
'hv approvals wait'). Otherwise the request uuid is printed and the wait
is a separate call.

--dry-run makes no network call at all, so the system is shown in the plan
exactly as you typed it (a name is resolved only on a real run).

Server-side: POST /api/automation/approvals.

```
hv approvals request <capability>... [--system NAME|UUID] [--reason TEXT] [--wait] [flags]
```

### Options

```
  -h, --help               help for request
      --intent string      what you are doing that needs this access — recorded on the approval row and shown to the reviewers deciding it as your stated claim
      --reason string      why you need these capabilities — shown verbatim to whoever decides (max 500 chars)
      --session string     session UUID whose system to request approval on (in place of --system)
      --system string      system to request approval on, by UUID or name (or pass --session)
      --timeout duration   with --wait: give up waiting after this long (the request stays open) (default 15m0s)
      --wait               block until the request is decided, then exit on the verdict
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

* [hv approvals](hv_approvals.md)	 - Request and track approval for gated capabilities

