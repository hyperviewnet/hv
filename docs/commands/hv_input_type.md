## hv input type

Type a text string

### Synopsis

Type a text string into whatever has keyboard focus — focus it first.

For GUI controls. Typing did not register in the elevated console (conhost)
window tested: run console commands through hv exec / hv spawn instead,
baking the command into an elevated launch ('hv guide admin').

```
hv input type [flags]
```

### Options

```
      --allow-secure            allow typing while a password field has focus; the server otherwise refuses it (409 ERR_AUTOMATION_SECURE_INPUT) — pass only when the person asked for that typing (server 4.3.28.0+, older systems exit 78)
      --delay-ms int            inter-keystroke delay in milliseconds
      --format string           with --observe window/screen: png | jpeg | webp (default png, or inferred from the --output extension)
      --height int              with --observe window/screen: scale the image to this height, 1-4096 px
  -h, --help                    help for type
      --if-active-pid int       only act if this PID owns the foreground window (0 = no guard)
      --intent string           free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --no-settle               with --wait: return as soon as the predicate holds, without waiting for the screen to stop changing
      --observe string          after the action (and --wait), return: tree | text:<name>[/<role>] | windows | window | screen — prefer tree or text over window/screen
      --observe-exact           with --observe text:: match the name byte for byte instead of forgivingly
      --observe-max-depth int   with --observe tree/text:: tree walk depth, 1-25 (default 8)
      --output string           with --observe window/screen: destination file, or '-' for raw image bytes on stdout (default: a temp file whose path is printed)
      --say string              Show this message on the remote screen while performing the action (needs ui.notify; ≤200 chars)
      --say-position string     with --say: screen anchor — top-left|top-center|top-right|bottom-left|bottom-center|bottom-right (default: keep the current one)
      --say-sticky              with --say: leave the message up until something replaces it or 'hv say --session <uuid> --clear' takes it down
      --session string          session UUID to target (required; printed by 'hv session start')
      --settle-timeout-ms int   with --wait: cap on waiting for the screen to stop changing, 0-5000 ms (default 2000)
      --text string             text to type (required)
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

* [hv input](hv_input.md)	 - Send mouse and keyboard input to a remote system

