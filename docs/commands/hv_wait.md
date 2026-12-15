## hv wait

Wait for a window, element or text, then observe — without acting

### Synopsis

Wait until something is true on the remote screen, let it settle, and return
an observation — the same phase --wait/--observe run after an action, with
no action in front.

```
hv wait --session <uuid> --wait gone:text:"Loading" --wait-timeout-ms 15000 --observe tree
hv wait --session <uuid> --wait window:"Save As" --observe window --output dialog.png
hv wait --session <uuid> --observe windows
hv wait --session <uuid> --observe screen --wait-display 1  # multi-display, nothing focused
```

Prefer the flags on the action itself ('hv input click … --wait …'): that
saves a round trip. Reach for 'hv wait' only when the trigger was not an hv
call — an app an 'hv exec' script launched, a background job, a dialog that
appears on its own.

Predicates (--wait):  stable | window:&lt;title or process&gt; | element:&lt;name&gt;[/&lt;role&gt;]

```
| text:<text> | process:<name>; gone:window:, gone:element:
and gone:text: wait for it to disappear. Names match
forgivingly (case, trailing …, mnemonics) unless --wait-exact.
```

--wait-app &lt;process&gt; scopes a window:/element:/text: match to one process
(forgiving), and lets 'window' take no name — 'hv wait --wait window
--wait-app CoreServicesUIAgent' waits for an untitled dialog. Not for
process: or stable. Needs server 4.3.28.0+.
Targets (--observe):  tree | text:&lt;name&gt;[/&lt;role&gt;] | windows | window | screen.

```
Prefer tree or text; window before screen.
```

--observe alone waits for the screen to settle (stable) first. A predicate
that never holds is not an error: the wait line says "not matched … (timeout)",
the observation is still returned, and hv wait exits 0 — read the observation
before retrying. Limits: --wait-timeout-ms ≤ 20000 (default 3000),
--settle-timeout-ms ≤ 5000 (default 2000), --wait-max-depth 1-25 (default 25;
8 before 4.3.38.0), --observe-max-depth 1-25 (default 8).

A multi-display box with no focused window answers reason display_ambiguous
for stable/window/windows/screen unless --wait-display names the display; an
id the box lacks answers display_not_found with no capture. A window: wait
scopes to the window it matched and needs no display.

Do not send input while your own wait is in flight — the server does not
queue input behind it. 'hv guide wait' has the full guidance.

Capabilities required: by predicate — window: window.read; element:/text:
ui.read; process: process.read; stable none. By target — tree/text: ui.read;
windows: window.read; window/screen: screen.read. Needs server 4.3.21.0+
(older systems exit 78); --wait-app needs 4.3.28.0+.

Output: the wait line, then the observation (tree/text/windows as text;
window/screen written like 'hv screenshot' — --output &lt;file&gt;, --output - for
raw bytes on stdout, else a temp file whose path is printed). --json prints
the full response.

```
hv wait --wait <predicate> | --observe <target> [flags]
```

### Options

```
      --format string           with --observe window/screen: png | jpeg | webp (default png, or inferred from the --output extension)
      --height int              with --observe window/screen: scale the image to this height, 1-4096 px
  -h, --help                    help for wait
      --intent string           free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --no-settle               with --wait: return as soon as the predicate holds, without waiting for the screen to stop changing
      --observe string          after the action (and --wait), return: tree | text:<name>[/<role>] | windows | window | screen — prefer tree or text over window/screen
      --observe-exact           with --observe text:: match the name byte for byte instead of forgivingly
      --observe-max-depth int   with --observe tree/text:: tree walk depth, 1-25 (default 8)
      --output string           with --observe window/screen: destination file, or '-' for raw image bytes on stdout (default: a temp file whose path is printed)
      --session string          session UUID to target (required; printed by 'hv session start')
      --settle-timeout-ms int   with --wait: cap on waiting for the screen to stop changing, 0-5000 ms (default 2000)
      --wait string             after the action, wait until: stable | window:<name> | element:<name>[/<role>] | text:<text> | process:<name> (gone: before window/element/text waits for it to disappear). Use only when you would otherwise screenshot next — 'hv guide wait'
      --wait-app process        with --wait: only match this process (forgiving); a window wait then needs no name (server 4.3.28.0+)
      --wait-display int        with --wait/--observe: the display id the wait and observation are about — needed on a multi-display box with no focused window (not the action's own --display)
      --wait-exact              with --wait: match the name byte for byte instead of forgivingly
      --wait-max-depth int      with --wait element:/text:: tree depth one probe walks, 1-25 (server default 25 on 4.3.38.0+, 8 before; LibreOffice Calc cells need 12 on older servers)
      --wait-timeout-ms int     with --wait: how long the predicate may take to hold, 1-20000 ms (default 3000; raise it for app launches)
      --width int               with --observe window/screen: scale the image to this width, 1-4096 px (aspect ratio kept)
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

