## hv input key

Press a key, or a modifier chord

### Synopsis

Send one key press. With --modifiers, the key and its modifiers form a
single chord — every modifier is held down while the key is clicked, then
released (a real Ctrl+S, not the two keys typed in turn).

```
hv input key --session <uuid> --key Return
hv input key --session <uuid> --key s --modifiers ctrl  # Ctrl+S
hv input key --session <uuid> --key Tab --modifiers alt  # Alt+Tab
hv input key --session <uuid> --key Left --modifiers ctrl,shift # Ctrl+Shift+Left
```

--key takes a key NAME. Canonical names:

```
Return Tab BackSpace Delete Escape Space Insert
Up Down Left Right Home End PageUp PageDown
F1 .. F24
a single character: a-z, A-Z, 0-9, or a symbol like / or $
```

Common aliases and any casing also work (the server normalizes them):
enter, esc, del, bksp, pgup, pgdn, ins, spacebar, f5, return, … Single
characters and symbols are never aliased — 'x' always types x.
--key A is Shift+a (a capital adds Shift unless ctrl/alt/meta is in the
chord); punctuation by name: slash, period, comma, minus, …; + is plus
(4.3.38.0+; before it --key A typed a and names were refused).

--modifiers are held during the key: ctrl, alt, shift, meta (meta is the
Super/Windows/Command key; win/super/cmd also accepted). Comma-separate
to combine.

From server 4.3.28.0 keyboard input is refused while a password field has
focus (409 ERR_AUTOMATION_SECURE_INPUT, naming the app, element and role) or,
on 4.3.38.0+, while focus cannot be read (reason focus_unknown); only keys that
type are refused — Tab, Shift+Tab, Escape, Return, arrows, Home/End/Page keys,
F-keys and Ctrl/Alt/Win chords pass. --allow-secure skips that check — pass it
only when the person asked for the typing.

--hold-ms N (1-10000) keeps the chord down N ms before releasing it, in one
call that returns after the release. A held letter auto-repeats on Linux,
not on Windows. To hold a key across calls, use key-down / key-up.

```
hv input key [flags]
```

### Options

```
      --allow-secure            allow typing while a password field has focus; the server otherwise refuses it (409 ERR_AUTOMATION_SECURE_INPUT) — pass only when the person asked for that typing (server 4.3.28.0+, older systems exit 78)
      --format string           with --observe window/screen: png | jpeg | webp (default png, or inferred from the --output extension)
      --height int              with --observe window/screen: scale the image to this height, 1-4096 px
  -h, --help                    help for key
      --hold-ms int             hold the chord down this many ms, 1-10000 (0 = a normal press)
      --if-active-pid int       only act if this PID owns the foreground window (0 = no guard)
      --intent string           free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --key string              key name (Return/enter, Escape/esc, Up, F5, …) or a single character
      --modifiers string        comma-separated modifiers held during the key: ctrl,alt,shift,meta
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

