# Sessions

Printed by `hv guide sessions`.

Every tool-call command names its session with --session &lt;uuid&gt;.
A session represents an open connection to one system, and carries the
capability list the API key has been granted on that system. There is no
default session.

Common flow:

```
hv systems list                      # find a system
hv session start my-laptop --task "Installing the build toolchain for OPS-4821"
                                     # create or reuse a session; prints its uuid
                                     # and a system-info snapshot (incl. display ids)
hv exec --session <uuid> -- ls       # pass that uuid on every command

hv system-info --session <uuid>      # re-fetch the live snapshot any time
hv session list                      # see what's open
hv session actions <uuid>            # replay what it did (--outcome error)
hv session end <uuid>                # close a session
```

--task is required at session start: one line, what you are there to do.
It is stored on the session record, so the guardian and any human deciding
an approval read it beside every action the session makes.
A reused session keeps its first task and reviewers judge your calls
against it; when your task changes, start with --new for a new session.

Take the uuid session start prints (--json: data.session_uuid) and pass
--session &lt;uuid&gt; on every command; with no flag the command exits 4. Two
systems means two sessions and two uuids. Lost the uuid? Run session start
again: it returns the session already open on that system.

session start first asks the console whether this hv is current (cached
a day; off: HV_VERSION_CHECK=0). "hv X is available ... Run 'hv upgrade'"
on stderr: run 'hv upgrade', then rerun. Exit 10: this hv is refused —
run 'hv upgrade' (or the install command printed) before anything else.
It then rewrites the nearest hv-installed skill when it differs from the
one built into this hv; Claude Code reads it next conversation. Off:
HV_SKILL_AUTOUPDATE=0.
