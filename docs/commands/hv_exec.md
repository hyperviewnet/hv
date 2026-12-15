## hv exec

Run a command, program, or script on a remote system

### Synopsis

Run a command synchronously on the system bound to the given session, and
wait for it to finish. Pick the mode by how your payload is shaped:

```
# command mode (default): a shell (--shell, else the native one) parses
# the joined args as one line. An arg with spaces must be the ONLY arg.
hv exec --session <uuid> -- ls -la /tmp
hv exec --session <uuid> -- 'bash -c "cd /tmp && ls"'
hv exec --session <uuid> --shell powershell -- Get-Process

# program mode (--program): runs argv = [program] ++ args directly, with
# NO shell. The args reach the OS verbatim, so nothing re-parses your
# quotes. Prefer this whenever the payload is precisely quoted.
hv exec --session <uuid> --program -- python3 -c 'print("x")'
hv exec --session <uuid> --program -- /usr/bin/grep -F 'a (b) c' /tmp/f

# script mode (--language): an interpreter runs a multi-statement body.
hv exec --session <uuid> --language python --script 'print("hi")'
hv exec --session <uuid> --language bash --script-file ./deploy.sh --arg prod --arg --verbose
```

Rule of thumb: command = a shell line you quoted yourself; program = this
exact binary with these exact args, no shell; script = a multi-statement
program in an interpreter.

Default behavior:

```
- stdout from the remote process is written to local stdout
- stderr from the remote is written to local stderr
- hv exec exits with the remote process exit code
- the command gets 30 s, --timeout up to 300; past it hv exits 124 and it
  may still be running. Longer jobs: hv spawn it writing output and EXIT=$?
  to a file, then --until-success -- 'grep -q ^EXIT= <file>' (hv guide actions)
```

With --json, the full ShellResultResponse envelope is printed.

If the OS puts up a dialog (a permission prompt, say), the command may not
run: blocked_by and prompt_text name the dialog, exit_code is -1, and the
dialog stays on screen. hv exec says so on stderr — answer the dialog, then
run the command again (server 4.3.28.0+ reports it; older servers do not).
With --dry-run, the planned request is printed without sending.

To launch a long-lived / GUI process without waiting, use 'hv spawn' instead.
Runs as the logged-in user, not elevated: 'hv guide admin'.

--say "&lt;text&gt;" puts that line on the remote screen while the command runs
(needs ui.notify — 'hv guide narration').

--wait &lt;predicate&gt; / --observe &lt;target&gt; run after the command, in the same
request: wait until what you expect is there (or gone), then return a tree,
text, window list or screenshot — use them when you would otherwise take a
screenshot next ('hv guide wait'). The wait line and observation go to stderr, since
stdout carries the remote command's output; --output - is refused for the same
reason.

Capabilities required: shell.exec.

If the capability policy sets shell.exec to Guardian or Human approval,
the call needs approval and exits 9 without running. Re-run it with
--request-approval (plus --approval-reason "&lt;why&gt;") to ask for approval
of this exact command — the account's guardian or a person decides,
reading the real command line rather than a capability code — then re-run
the command unchanged once it is approved.

```
hv exec [flags] -- <command> [args...]
```

### Options

```
      --approval-reason string   with --request-approval: why you need to run this, shown verbatim to whoever decides (max 500 chars)
      --arg stringArray          script mode: positional arg passed to the script (repeatable)
      --cwd string               working directory on the remote system
      --for duration             with --until-success: give up after this long (default 10m0s)
      --format string            with --observe window/screen: png | jpeg | webp (default png, or inferred from the --output extension)
      --height int               with --observe window/screen: scale the image to this height, 1-4096 px
  -h, --help                     help for exec
      --intent string            why this command is being run (recorded on the session's action log and shown to reviewers as your stated claim)
      --language string          script mode: interpreter (python, powershell, pwsh, bash, cmd)
      --no-settle                with --wait: return as soon as the predicate holds, without waiting for the screen to stop changing
      --observe string           after the action (and --wait), return: tree | text:<name>[/<role>] | windows | window | screen — prefer tree or text over window/screen
      --observe-exact            with --observe text:: match the name byte for byte instead of forgivingly
      --observe-max-depth int    with --observe tree/text:: tree walk depth, 1-25 (default 8)
      --output string            with --observe window/screen: destination file, or '-' for raw image bytes on stdout (default: a temp file whose path is printed)
      --poll duration            with --until-success: pause between attempts (default 5s)
      --program                  program mode: run argv after -- directly, no shell (first token is the program, the rest are args verbatim)
      --request-approval         if the call is blocked by the approval gate, ask for approval of this exact call — the account's guardian or a person decides (exits 9; re-run the same command once approved)
      --say string               Show this message on the remote screen while performing the action (needs ui.notify; ≤200 chars)
      --say-position string      with --say: screen anchor — top-left|top-center|top-right|bottom-left|bottom-center|bottom-right (default: keep the current one)
      --say-sticky               with --say: leave the message up until something replaces it or 'hv say --session <uuid> --clear' takes it down
      --script string            script mode: inline script body
      --script-file string       script mode: read the script body from this local file
      --session string           session UUID to target (required; printed by 'hv session start')
      --settle-timeout-ms int    with --wait: cap on waiting for the screen to stop changing, 0-5000 ms (default 2000)
      --shell string             bash, sh, cmd, powershell or pwsh (default: the native shell — cmd on Windows, bash elsewhere)
      --stdin string             string sent on the remote process's stdin
      --timeout int              seconds the command may run (default 30, max 300); past it hv exits 124
      --until-success            re-run until the command exits 0; exit 124 if it still fails after --for
      --wait string              after the action, wait until: stable | window:<name> | element:<name>[/<role>] | text:<text> | process:<name> (gone: before window/element/text waits for it to disappear). Use only when you would otherwise screenshot next — 'hv guide wait'
      --wait-app process         with --wait: only match this process (forgiving); a window wait then needs no name (server 4.3.28.0+)
      --wait-display int         with --wait/--observe: the display id the wait and observation are about — needed on a multi-display box with no focused window (not the action's own --display)
      --wait-exact               with --wait: match the name byte for byte instead of forgivingly
      --wait-max-depth int       with --wait element:/text:: tree depth one probe walks, 1-25 (server default 25 on 4.3.38.0+, 8 before; LibreOffice Calc cells need 12 on older servers)
      --wait-timeout-ms int      with --wait: how long the predicate may take to hold, 1-20000 ms (default 3000; raise it for app launches)
      --width int                with --observe window/screen: scale the image to this width, 1-4096 px (aspect ratio kept)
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

