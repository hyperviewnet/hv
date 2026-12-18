# Capabilities

Printed by `hv guide capabilities`.

Capabilities are the unit of authorization on a session. The full
catalog (currently 18 entries) is bundled into this binary and printed by:

```
hv capabilities list
```

To see which ones are *actually* granted on a session:

```
hv capabilities check --session <uuid>
```

The output groups capabilities into three states. Read it to answer the
person or to understand a refusal; it is not needed before acting — the
console decides when a call is made:

```
granted            usable right now
approval_required  granted, but needs approval from the account's
                   guardian or a person first — see 'hv guide approvals'
denied             not granted at all
```

'risky_granted' is the usable-now subset that changes state.
A capability-denied error from any tool-call command maps to exit 3 with
a clear message; an approval-gated one maps to exit 9.

Risky (state-changing) capabilities: shell.exec, shell.spawn,
file.write, clipboard.write, system.auth, session.record.
