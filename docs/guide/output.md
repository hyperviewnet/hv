# Output conventions

Printed by `hv guide output`.

Text mode (default) is for humans. --json is the scriptable contract.

JSON success envelope (stdout):

```
{"data": <result>, "version": "1"}
```

JSON error envelope (stderr):

```
{"error": {"code": "...", "message": "...", "details": {}}, "exit_code": <n>}
```

Exit codes are stable across CLI versions:

```
0 success    | 5 not found  | 78 feature not yet available
1 user error | 6 backend 5xx
2 no creds   | 7 network
3 auth/cap   | 8 integrity
4 no session | 9 approval required ('hv guide approvals')
10 this hv is disabled or unknown on the console: run 'hv upgrade'
11 outcome unknown: an action was sent, no answer came back
124 remote command timed out (may still be running), or --until-success ran out
```

ERR_AUTOMATION_SYSTEM_RECONNECTING (exit 6): nothing was sent; hv already
waited and retried for 90s, so the system is still offline — retry later.
ERR_AUTOMATION_SYSTEM_UNREACHABLE (exit 6): nothing ran; safe to try again
(an action without dispatched false exits 11).
ERR_AUTOMATION_OUTCOME_UNKNOWN (exit 11, dispatched "unknown"): the action
was sent, no answer came back; it may or may not have run — check the
system before repeating it. hv's own deadline on an action exits 11 too;
on a read, 7 (safe to repeat).

--dry-run is honored by every write tool-call subcommand. It prints the
planned request (URL, body, capabilities needed) without sending.
