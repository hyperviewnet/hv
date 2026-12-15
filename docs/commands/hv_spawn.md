## hv spawn

Launch a process on a remote system without waiting (returns its PID)

### Synopsis

Start a process fire-and-forget on the system bound to the given session and
return its PID immediately. No output is captured and no timeout applies — use
this for GUI apps and long-lived processes that must outlive the call.

```
# command mode (default): a shell parses the joined args as one line;
# an arg with spaces must be the ONLY arg
hv spawn --session <uuid> -- pinta /home/user/pic.png
hv spawn --session <uuid> -- mspaint  # cmd on Windows

# program mode (--program): runs argv = [program] ++ args directly, no
# shell — args reach the OS verbatim. Prefer for precisely-quoted paths.
hv spawn --session <uuid> --program -- /usr/bin/notepad '/tmp/my file.txt'

# script mode (--language)
hv spawn --session <uuid> --language python --script-file ./worker.py --arg --daemon
```

A command spawn takes NO args (put the whole command line after --); program
and script modes take an explicit arg vector. The spawned child runs as the
interactive logged-in user, so a GUI window only appears when a user is
logged in. It is non-elevated (the UAC-filtered token on Windows, like hv
exec); to elevate, RunAs + click UAC Yes — see 'hv guide admin'.

On server 4.3.27.0+ a --program GUI launch comes to the front and the
response names its window. Raised is not ready: --wait window:&lt;name&gt; still
waits for it. That server waits up to 5 s for a window before answering, so
pass --no-bring-to-front for background processes (ffmpeg, recorders,
servers) that never open one.

--say "&lt;text&gt;" puts that line on the remote screen while the process is
launched (needs ui.notify — 'hv guide narration').

--wait &lt;predicate&gt; / --observe &lt;target&gt; run after the launch, in the same
request: wait until what you expect is there (or gone), then return a tree,
text, window list or screenshot — use them when you would otherwise take a
screenshot next ('hv guide wait'). For a launch, wait for the app's window (or for its
splash to go), and raise --wait-timeout-ms — stable is not a launch predicate:

```
hv spawn --session <uuid> --wait window:calculator --wait-timeout-ms 10000 --observe tree --program -- gnome-calculator
```

hv flags, --wait/--observe included, go before --; everything after it is
the remote command.

Capabilities required: shell.spawn.

If the capability policy sets shell.spawn to Guardian or Human approval,
the call needs approval and exits 9 without running. Re-run it with
--request-approval (plus --approval-reason "&lt;why&gt;") to ask for approval
of this exact launch — the account's guardian or a person decides — then
re-run the command unchanged once it is approved.

```
hv spawn [flags] -- <command> [args...]
```

### Options

```
      --approval-reason string   with --request-approval: why you need to run this, shown verbatim to whoever decides (max 500 chars)
      --arg stringArray          script mode: positional arg passed to the script (repeatable)
      --cwd string               working directory on the remote system
      --format string            with --observe window/screen: png | jpeg | webp (default png, or inferred from the --output extension)
      --height int               with --observe window/screen: scale the image to this height, 1-4096 px
  -h, --help                     help for spawn
      --intent string            free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --language string          script mode: interpreter (python, powershell, pwsh, bash, cmd)
      --no-bring-to-front        don't raise or wait for a window (4.3.27.0+); use for background processes
      --no-settle                with --wait: return as soon as the predicate holds, without waiting for the screen to stop changing
      --observe string           after the action (and --wait), return: tree | text:<name>[/<role>] | windows | window | screen — prefer tree or text over window/screen
      --observe-exact            with --observe text:: match the name byte for byte instead of forgivingly
      --observe-max-depth int    with --observe tree/text:: tree walk depth, 1-25 (default 8)
      --output string            with --observe window/screen: destination file, or '-' for raw image bytes on stdout (default: a temp file whose path is printed)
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

