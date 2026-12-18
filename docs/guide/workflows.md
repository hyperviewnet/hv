# Common workflows

Printed by `hv guide workflows`.

Take a screenshot and inspect the active window:

```
hv session start my-laptop --task "<what the session is for>"
hv screenshot --session <uuid> --output ./shot.png  # single-display box: no --display needed
hv window list --session <uuid> --json | jq '.data.windows[] | select(.is_focused)'
# multi-display: pass --display <id> from the session-start snapshot
```

Run a script and check its output:

```
hv exec --session <uuid> -- 'uname -a; uptime'  # the whole line as ONE argument
# exit code propagates: 0=success, anything else=remote process exit code
```

Run an exact program with no shell (quotes survive verbatim):

```
hv exec --session <uuid> --program -- python3 -c 'print("hello (world)")'
# use --program when command mode's shell would mangle quotes/parens
```

Transfer a file and verify:

```
hv file put --session <uuid> ./hello.txt /tmp/hello.txt
hv file get --session <uuid> /tmp/hello.txt -o /tmp/roundtrip.txt
diff hello.txt /tmp/roundtrip.txt
```

Drive a GUI app by element name (no screenshot-and-guess loop):

```
# launch, wait for its window, and see what it exposes — one call
hv spawn --session <uuid> --wait window:calculator --wait-timeout-ms 10000 --observe tree -- gnome-calculator
hv input click --session <uuid> --element 9 --role button --app gnome-calculator
hv ui get-text --session <uuid> --focused     # assert state without a screenshot
# fall back to pixel clicks (screenshot + input click --x/--y) only for
# apps with no accessibility tree
```

Say why an action is happening, where it is not obvious:

Add --intent to a screenshot to say what you expect to see ("expect File menu
open"), and to an exec when the command's purpose wouldn't be clear to someone
reading the session's action log. Nothing else needs one. If you are only
confirming a UI state, use 'hv ui find' or
'hv ui get-text --session &lt;uuid&gt; --focused' instead — it is faster than a
screenshot.

```
hv screenshot --session <uuid> --intent "expect the Save As dialog open"
hv exec --session <uuid> --intent "checking the agent version before the upgrade" -- hv --version
```

The note is read as your own claim about the call: it lands on the session's
action log, and on the approval row when a blocked call is re-run with
--request-approval.

Find and launch an app in two calls (no guessing with 'which'):

```
hv apps list --session <uuid> --filter draw --json             # -> launch.spawn_argv, e.g.
                                              #    ["/usr/bin/libreoffice","--draw"]
hv spawn --session <uuid> --program -- /usr/bin/libreoffice --draw  # the argv, verbatim
# 'hv apps list --category Graphics' finds candidates by role instead of
# name; an appx entry's spawn returns the launcher's pid, not the app's —
# confirm with 'hv window list' rather than 'hv process get'.
```

Drag-and-drop and launch a GUI app:

```
hv input drag --session <uuid> --display <id> --point 120,640 --point 700,300  # drag an icon
hv input drag --session <uuid> --from-element Firefox --to-element Applications --window Firefox --from-role image --to-role image
hv spawn --session <uuid> -- pinta /tmp/image.png              # launch, don't wait
```

Drive a window and the remote desktop session:

```
hv window list --session <uuid> --json | jq '.data.windows[] | {id:.window_id, title}'
hv window maximize --session <uuid> 42
echo "$REMOTE_PW" | hv desktop login --session <uuid> --username alice --password-stdin
```

Probe before acting (no side effects):

```
hv inspect my-laptop --json    # OS, displays, active window, granted caps
```
