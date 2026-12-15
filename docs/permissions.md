# Permissions and approvals

HyperView checks every action before it runs. The agent asks, HyperView decides, and only then does the action run on the computer you chose. The rules belong to the account: the agent can't change them, and it can't talk to the reviewer.

- [The four answers](#the-four-answers)
- [Access rules](#access-rules)
- [Seeing what a key may do](#seeing-what-a-key-may-do)
- [Asking for approval](#asking-for-approval)
- [What the approver grants](#what-the-approver-grants)
- [The action log](#the-action-log)

## The four answers

Each capability an agent could use (take a screenshot, click, type, run a command, write a file, …) gets one of four answers for a given API key. The key's policy sets them; the [quickstart](quickstart.md) uses the built-in **Approval for risky** policy.

| Answer | What happens |
|---|---|
| **Allowed** | runs without a check |
| **Guardian** | reviewed by a second AI from a different company |
| **Human approval** | waits for a person, in the console or by email |
| **Denied** | never runs |

An approval, from the Guardian or from a person, belongs to the **API key and the system**, not to a session. A grant outlives the session that asked for it: if the session ends while the agent waits for a decision, it opens a new one with `hv session start <system>` and tries again.

The capabilities that change something on the computer are `shell.exec`, `shell.spawn`, `file.write`, `clipboard.write`, `system.auth` and `session.record`. `hv capabilities list` prints the whole catalog, which is built into `hv`.

## Access rules

Access rules decide which computers a key can reach. `hv systems list` shows the systems the current key can reach.

Opening a session can be gated too. If it is, `hv session start <system>` exits 9 naming `session.open` before anything reaches the computer, and prints the request to run; see [Asking for approval](#asking-for-approval).

## Seeing what a key may do

```sh
hv capabilities check --session <uuid>
```

It reports the capabilities on that session in three groups:

| Group | Meaning |
|---|---|
| `granted` | usable now |
| `approval_required` | granted, but each use needs a yes first: the Guardian or Human approval answers |
| `denied` | not granted at all |

`risky_granted` lists the capabilities in `granted` that change something on the computer.

When a command hits a rule, the exit code says which:

| Exit code | Meaning |
|---|---|
| 3 | the capability is denied (or the credentials were rejected) |
| 9 | the capability needs an approval; the call did not run |

An agent should read `hv capabilities check` at the start of a task, not after a failure. If a command is denied, it should tell the user, not try again.

Exit 3 with `ERR_AUTOMATION_OS_PERMISSION_MISSING` is something else: the operating system of the computer (macOS privacy settings, a Wayland portal) is blocking HyperView. It is not a HyperView rule, and trying another way hits the same block. A person at the computer has to change the setting the error names. `hv session start` and `hv inspect` show these OS permissions up front.

## Asking for approval

### For one exact call (the usual way)

Run the blocked command again with `--request-approval`. The request carries the real command line, so whoever reviews the request, the account's Guardian or a person, reads exactly what will run and approves exactly that:

```sh
hv exec --session <uuid> -- ./build.sh                 # exits 9: needs approval
hv exec --session <uuid> --request-approval \
    --approval-reason "Building the release for OPS-4821" -- ./build.sh
hv approvals wait <approval-uuid>                      # blocks until decided
hv exec --session <uuid> -- ./build.sh                 # the same command again
```

- The request shows up under Approvals in the console and in email.
- `--request-approval` exits 9 either way: it asks, it does not run the call. When the call is already allowed, the flag does nothing, so it is always safe to pass.
- After approval, run the **same** command again. Change one character and it is a different call, which needs its own approval.
- It works for the commands that build a payload: `hv exec`, `hv spawn`, `hv file` writes, `hv clipboard set` and `hv desktop` login and unlock (the capabilities `shell.exec`, `shell.spawn`, `file.write`, `clipboard.write`, `system.auth`).

### For a whole capability

For any other capability, or when the agent needs a capability for many calls, ask for it as a whole:

```sh
hv approvals request --system buildbox shell.exec file.write \
    --reason "Installing the build toolchain for ticket OPS-4821"
```

Approving this grants every call of those capabilities until the grant expires. Approvers are less likely to say yes to it than to an exact call.

Who reviews it depends on what it asks for:

- Every capability in the request is set to Guardian, and none of them has an exact-call form (screenshots, mouse, keyboard and the others outside the five listed above): the Guardian decides the request once, and its yes covers every call until the grant expires.
- The request names one of the five capabilities that have an exact-call form, or a capability set to Human approval: it waits for a person.

`hv approvals request` prints which of the two is reviewing.

When `hv session start` exits 9 naming `session.open`, it prints the request to run, with the system already resolved and the session's `--task` carried over as `--intent`:

```sh
hv approvals request --system <uuid> session.open --intent "<your task>"
```

The session does not exist yet, so the intent is the only way the reviewer, the account's Guardian or a person, sees what it is for.

### Rules for requests

- One request may be open per API key and system at a time. A second returns `ERR_APPROVAL_ALREADY_PENDING` with the id of the open one, so put every capability needed into one request.
- `--reason` (`--approval-reason` on a command) is shown word for word to whoever reviews the request, the account's Guardian or a person, below the call itself. Write it for them: what you are about to do and why it needs this access. "shell.exec for automation" gets denied; "Installing the toolchain requested in OPS-4821" gets read.
- `--intent` is recorded on the approval request too, and read alongside the reason. Keep the two consistent.

### Waiting and checking

```sh
hv approvals wait <uuid>             # blocks until decided
hv approvals status <uuid>           # reads it once, exits 0 whatever the answer
hv approvals list --session <uuid>   # this key's open requests and live grants on the session's system
```

| `hv approvals wait` exit code | Meaning |
|---|---|
| 0 | approved: the grant is live for a limited time, so act now |
| 3 | denied, or revoked after a yes |
| 1 | expired with no decision, or your `--timeout` ran out (the request stays open) |

A denial is a decision, not an error. The agent should report it to whoever asked for the work and stop: not ask again for the same capability, and not look for another way to the same result. A revocation during a task means stop using those capabilities now.

## What the approver grants

The approver chooses how wide the grant is, and can narrow or widen what was asked:

| Grant | Covers |
|---|---|
| one use of this exact call | spent when it runs; a second run needs a new approval |
| this exact call | only that call, until the grant expires |
| all calls of the capability | the whole capability, until the grant expires |

`hv approvals status <uuid>` shows the exact call a grant covers.

## The action log

Every action is logged with the agent's stated reason.

- `hv session start <system> --task "..."` states what the session is for, and is required. It is stored on the session, so the Guardian and anyone deciding an approval read it beside every action the session makes. A second `hv session start` on the same system returns the session already open there, which keeps its first task, and reviewers judge the calls against that task. When the task changes, `hv session start <system> --new --task "..."` ends the open session (for every agent using the key on that system) and opens a fresh one.
- `--intent "..."` on a command says why that one call is made, where it isn't obvious: `hv screenshot --session <uuid> --intent "expect the Save As dialog open"`. It is recorded on the session's action log and shown to the people who own the system; it never reaches the computer itself. It is optional, and at most 500 characters.
- `hv session actions <session-uuid>` prints the log of a session the current key opened: one row per call, oldest first, with the outcome (`ok`, `error` or `denied`) and the error code of anything that failed. `--outcome error` keeps only failures, `--all` reads to the end, `--json` gives every row in full.
