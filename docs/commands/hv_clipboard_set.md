## hv clipboard set

Write the remote clipboard

### Synopsis

Write text to the remote clipboard. Either --text or --stdin must be set.

With --dry-run, the planned request is printed without sending.

--say "&lt;text&gt;" puts that line on the remote screen while the clipboard is
written (needs ui.notify — 'hv guide narration').

--wait &lt;predicate&gt; / --observe &lt;target&gt; run after the write, in the same
request: wait until what you expect is there (or gone), then return a tree,
text, window list or screenshot — use them when you would otherwise take a
screenshot next ('hv guide wait').

If the capability policy sets clipboard.write to Guardian or Human
approval, the call needs approval and exits 9 without running. Re-run it
with --request-approval (plus --approval-reason "&lt;why&gt;") to ask for
approval of this exact write — the account's guardian or a person
decides, seeing a preview of the text — then re-run the command unchanged
once it is approved.

```
hv clipboard set [flags]
```

### Options

```
      --approval-reason string   with --request-approval: why you need to run this, shown verbatim to whoever decides (max 500 chars)
      --format string            with --observe window/screen: png | jpeg | webp (default png, or inferred from the --output extension)
      --height int               with --observe window/screen: scale the image to this height, 1-4096 px
  -h, --help                     help for set
      --intent string            free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --no-settle                with --wait: return as soon as the predicate holds, without waiting for the screen to stop changing
      --observe string           after the action (and --wait), return: tree | text:<name>[/<role>] | windows | window | screen — prefer tree or text over window/screen
      --observe-exact            with --observe text:: match the name byte for byte instead of forgivingly
      --observe-max-depth int    with --observe tree/text:: tree walk depth, 1-25 (default 8)
      --output string            with --observe window/screen: destination file, or '-' for raw image bytes on stdout (default: a temp file whose path is printed)
      --request-approval         if the call is blocked by the approval gate, ask for approval of this exact call — the account's guardian or a person decides (exits 9; re-run the same command once approved)
      --say string               Show this message on the remote screen while performing the action (needs ui.notify; ≤200 chars)
      --say-position string      with --say: screen anchor — top-left|top-center|top-right|bottom-left|bottom-center|bottom-right (default: keep the current one)
      --say-sticky               with --say: leave the message up until something replaces it or 'hv say --session <uuid> --clear' takes it down
      --session string           session UUID to target (required; printed by 'hv session start')
      --settle-timeout-ms int    with --wait: cap on waiting for the screen to stop changing, 0-5000 ms (default 2000)
      --stdin                    read text from stdin (mutually exclusive with --text)
      --text string              text to write to the remote clipboard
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

* [hv clipboard](hv_clipboard.md)	 - Read and write the remote clipboard

