# Approvals

Printed by `hv guide approvals`.

Some capabilities your key is granted are set to Guardian or Human
approval by the account's capability policy: the account's guardian or a
person must say yes first. This is the agent-identity analog of MFA — the
key proves what it may do, a reviewer confirms that it should, right now,
for this reason.

Approvals belong to your API KEY + the SYSTEM, not to a session. A grant
survives the session that triggered it: if your session idles out while
you wait for a decision, reopen it ('hv session start &lt;system&gt;') and
retry — the approval is still good.

You find out when a call is blocked: any tool command exits 9
(ERR_AUTOMATION_APPROVAL_REQUIRED) naming the capability.

If the session was opened for another task, start it again with --new and
the current task before you request: the approver reads the session's task.

PREFER A BOUND REQUEST. Re-run the blocked command with
--request-approval and the CLI asks about that exact call: the approver
reads your real command line, not a capability code, and approves exactly
it. Blanket asks ("let me run shell.exec") are what gets denied.

```
hv exec --session <uuid> -- ./build.sh         # exits 9: gated
hv exec --session <uuid> --request-approval \
    --approval-reason "Building the release for OPS-4821" -- ./build.sh
hv approvals wait <approval-uuid>              # blocks until decided
hv exec --session <uuid> -- ./build.sh         # re-run the SAME command
```

Pass --request-approval when you re-run a blocked call. It still exits 9:
the call did not run.

Bindable capabilities are shell.exec, shell.spawn, file.write,
clipboard.write and system.auth — the commands that build a payload. For
anything else, or to ask for a whole capability after a refusal, request
by code:

```
hv approvals request --system buildbox shell.exec file.write \
    --reason "Installing the build toolchain for ticket OPS-4821"

hv approvals status <uuid>   non-blocking read; exits 0 whatever the verdict
                             (shows the exact call a bound grant covers)
hv approvals list --session <uuid>
                             this key's open requests + live grants on
                             the session's system
```

session.open: opening a session on a machine can itself be gated. Then
'hv session start &lt;system&gt;' exits 9 naming session.open, before any
traffic reaches the machine. It prints the request to run, with the
system already resolved to its uuid and your --task carried over as
--intent — run that, wait, then start again:

```
hv approvals request --system <uuid> session.open --intent "<your task>"
```

Passing the task matters here: the session does not exist yet, so it is
the only way the reviewer (the account's guardian or a person) sees what
you are opening it for.

One request per (key, system) at a time. A second returns
ERR_APPROVAL_ALREADY_PENDING with the uuid of the open one: wait on that.

The reason is shown verbatim to whoever reviews the request, the account's
guardian or a person, below the actual call. Write it for them: what you
are about to do and why it needs this access. "shell.exec for automation" gets denied; "Installing the toolchain
requested in OPS-4821" gets read.

--intent rides the approval request as well as the action commands (both
the automatic one from --request-approval and a hand-written
'hv approvals request --intent "..."'), so it is recorded on the approval
row and read alongside the reason — keep the two consistent.

Exit codes from 'hv approvals wait':

```
0  APPROVED — the grant is live for a limited window; act now, and
   re-request if you come back later and it has lapsed
3  DENIED or REVOKED — the guardian or a person said no. Report it and
   stop; do not re-request the same capability
1  EXPIRED (nobody decided in time), or your local --timeout elapsed
   (the request stays open — 'hv approvals status' still reads it)
```

On APPROVED, read what was actually granted — the approver picks the
width, and may narrow your request or widen it:

```
"one use of this exact call"  spent the moment it runs; a second run
                              needs a new approval
"this exact call"             only that call, until the grant expires
"all <codes> calls"           the whole capability, until it expires
```

A denial is a decision, not an error. Report it to whoever asked you to
do the work and stop; do not re-request the same capability, look for
another route to the same effect, or treat exit 3 as something to retry
around. A revocation mid-task means stop using those capabilities now.
