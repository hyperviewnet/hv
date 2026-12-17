# Action reference

Printed by `hv guide actions`.

Every automation action the backend exposes has a CLI command. Grouped
by the capability each requires:

system.info:

```
hv system-info --session <uuid>             # live OS / displays / active-window snapshot
                                            # the displays list is the source of display ids
```

screen.read:

```
hv screenshot --session <uuid> [--display ID | --window ID] [--region x,y,w,h] [--format webp|jpeg|png] [--include-narration] [-o file]
hv inspect <system>                         # system-info snapshot (read-only)
# Omit --display/--window to auto-resolve a single-display box; multiple
#   displays return an ambiguity error listing the ids (exit 1).
# --region crops an image-local rectangle before scaling.
# The response carries session_state (locked/logged_out explains a black
#   frame; locked with a UAC dialog is the Secure Desktop: 'hv guide admin')
#   and display_power where the server reports it (also on
#   'hv system-info'); window captures echo the captured window_id.
```

ui.read (accessibility tree — find elements by name/role instead of pixels):

```
hv ui find --session <uuid> --name S [--role R] [--app NAME] [--window ID] [--limit N] [--exact] [--include-hidden]
hv ui tree --session <uuid> [--app NAME] [--window ID] [--max-depth N] [--role R ...]
hv ui get-text --session <uuid> (--element-id ID | --focused)
hv ui at-point --session <uuid> --display D --x X --y Y  # the element under a point; the check --element clicks run
hv input click --session <uuid> --element NAME [--role R] [--app NAME] [--exact]  # find + click center (also needs input.mouse); refuses when the screen disagrees
# Names match forgivingly: case, whitespace, a trailing "…" and mnemonics
#   are ignored and the best rank wins (exact > prefix > substring; find's
#   MATCH column says which) — "save as" finds "Save As…". --exact compares
#   byte for byte. --app is a case-insensitive substring of the process or
#   executable name (msedge, soffice), not the window title; on Windows only
#   the app's first top-level window is searched (--window ID for another).
#   Roles take platform synonyms too
#   (push_button, menuitem, checkbox); an unknown one is refused with the list.
# Elements carry a normalized role (button, menu_item, edit, tab_item, ...),
#   display-local bounds a click can target, and an opaque id for get-text.
# Menu items are exposed without opening the menu. Password values read
#   as "[redacted]". Qt apps need QT_ACCESSIBILITY=1, Electron apps
#   --force-renderer-accessibility; a no-tree app is reported clearly.
```

ui.notify (say what you are doing, on the person's screen — 'hv guide narration'):

```
hv say --session <uuid> "<text>" [--sticky | --duration MS] [--position bottom-center]
hv say --session <uuid> --clear
# and as a ride-along on any action that changes something:
#   <any write command> --say "<text>" [--say-sticky] [--say-position ANCHOR]
# One slot: a new message replaces the previous one. View-only capability,
#   so narrating never needs control. Needs server 4.3.1.0+ (older ones run
#   the action and report message_displayed=false; 'hv say' exits 78).
```

input.mouse:

```
hv input click --session <uuid>  --display ID --x X --y Y [--button left|right|middle] [--clicks N] [--modifiers shift]
hv input move --session <uuid>   --display ID --x X --y Y
hv input drag --session <uuid>   --display ID --point X,Y --point X,Y [...] [--button] [--duration-ms MS] [--modifiers ctrl]
hv input drag --session <uuid>   --from-element NAME --to-element NAME [--app A] [--to-app A]  # find both, centre to centre (also ui.read)
hv input scroll --session <uuid> --display ID --x X --y Y [--dx N] [--dy N]
hv input mouse-down --session <uuid> [--button B] [--display ID --x X --y Y] [--timeout-ms MS]  # stays down
hv input mouse-up --session <uuid>   [--button B] [--display ID --x X --y Y]
# --display takes an OS display id from 'hv system-info' (no implicit 0); it is required
#   on click/move/drag/scroll, optional on mouse-down/up (all of --display/--x/--y or none).
# --modifiers on click/drag holds ctrl/alt/shift/meta for that one gesture (shift-click).
```

input.keyboard:

```
hv input type --session <uuid> --text "..." [--delay-ms MS] [--allow-secure]
hv input key --session <uuid>  --key Return [--modifiers ctrl,shift] [--hold-ms MS]  # modifiers form a chord (ctrl+shift+Return)
hv input key-down --session <uuid> --key shift [--timeout-ms MS]   # ONE key name, not a chord; stays down
# 4.3.28.0+: typing is refused (409 ERR_AUTOMATION_SECURE_INPUT) while a password field
#   has focus, or (reason focus_unknown) focus cannot be read; Tab, Escape, Return, arrows
#   and chords pass. --allow-secure (type/key/key-down) skips it — only when the person asked.
# --key A is Shift+a (a capital adds Shift unless ctrl/alt/meta is in the chord); punctuation
#   by name: slash, period, comma, minus, …; + is plus (4.3.38.0+; before it --key A typed a and names were refused)
hv input key-up --session <uuid>   --key shift
# --key canonical names: Return Tab BackSpace Escape Delete Space Insert
#   Up Down Left Right Home End PageUp PageDown F1-F24, or a single character.
#   Common aliases and any casing also parse (enter, esc, del, bksp, pgup,
#   pgdn, ins, spacebar, f5, ...); single characters/symbols are never aliased.
# --modifiers held during the key: ctrl, alt, shift, meta (Super/Win/Cmd
#   — win/super/cmd also accepted).
# --hold-ms (1-10000) keeps the chord down that long, in one call.
```

held input (mouse-down/key-down; release with mouse-up/key-up or hv input release-all,
needs no capability; --timeout-ms 1000-300000, default 120000; server 4.3.26.0+):

```
# Held state is per machine, shared with every session and person on it.
# The human always wins: a release by someone else makes your next input exit 1
#   (ERR_AUTOMATION_INPUT_WAS_RELEASED) unsent — take a screenshot, repeat from the press.
# Run release-all when the run ends or the state is unknown. A held letter
#   auto-repeats on Linux, not on Windows.
```

shell.exec:

```
hv exec --session <uuid> [--shell S] -- <command...>  # command mode: a shell re-parses the line
                                            #   (default: target's native shell — cmd on Windows, bash elsewhere)
hv exec --session <uuid> --program -- <prog> [args...]  # program mode: exact argv, NO shell
hv exec --session <uuid> --language python --script '...' | --script-file f [--arg A ...]  # script mode
hv exec --session <uuid> -- 'echo "hi"'  # Windows: cmd.exe /S /C "<line>", quotes survive (4.3.38.0+)
hv exec --session <uuid> --shell powershell -- 'Start-Sleep 4'  # sleep: Start-Sleep or ping -n; timeout /t exits 1 (stdin redirected)
# An arg with spaces must be the only arg after -- (hv exec -- 'a && b'), else exit 1.
# Budget: 30 s, --timeout up to 300; past it exit 124, and it may still be running.
#   Longer: spawn it with output and status to a file, poll for the status line:
hv spawn --session <uuid> -- 'make test > /tmp/job.log 2>&1; echo EXIT=$? >> /tmp/job.log'
hv exec --session <uuid> --until-success --poll 10s --for 30m -- 'grep -q ^EXIT= /tmp/job.log'
hv exec --session <uuid> -- 'cat /tmp/job.log'
# 4.3.28.0+: an OS dialog can end an exec (blocked_by/prompt_text; exit_code -1, the
#   command did NOT run). The dialog stays up: answer it (hv window list marks dialogs), re-run.
```

shell.spawn:

```
hv spawn --session <uuid> [--shell S] -- <command...>  # fire-and-forget, returns PID
hv spawn --session <uuid> --program -- <prog> [args...]  # program mode (exact argv, no shell)
# 4.3.27.0+: a GUI app comes to the front and the response names its window.
#   Raised is not ready: --wait window:<name> still waits for it. Background
#   process (ffmpeg, recorder, server)? Pass --no-bring-to-front: else the
#   server waits up to 5 s for a window that never comes
hv spawn --session <uuid> --language python --script-file f [--arg A ...]
```

post-action wait/observe ('hv guide wait') — on input click/move/drag/scroll/
type/key, clipboard set, exec, spawn, and window focus/move/resize/minimize/
maximize/restore/close:

```
<action> --wait PREDICATE [--wait-timeout-ms MS] [--no-settle | --settle-timeout-ms MS]
         [--wait-exact] [--wait-max-depth N] [--wait-display ID] [--wait-app PROCESS]
         --observe TARGET [--observe-exact] [--observe-max-depth N]
         [--output FILE|-] [--format png|jpeg|webp] [--width W] [--height H]
hv wait --session <uuid> (--wait PREDICATE | --observe TARGET) [same flags]  # no action in front
# PREDICATE: stable | window:NAME | element:NAME[/ROLE] | text:TEXT | process:NAME,
#   gone: before window/element/text. TARGET: tree | text:NAME[/ROLE] | windows | window | screen.
# Use on an action whose effect you would check. A timeout exits 0 with the
#   observation. hv window resize sizes images with --observe-width/--observe-height.
#   Needs server 4.3.21.0+ (older systems exit 78).
```

system.apps (discover what's launchable, then feed spawn):

```
hv apps list --session <uuid> [--filter SUBSTR] [--category NAME] [--include-hidden]
# Enumerates the OS launcher registry (.desktop entries on Linux; Start
#   Menu / App Paths / AppX on Windows) — not the package manager — so
#   every entry is something a user could launch. Each carries a
#   launch.spawn_argv that works verbatim as 'hv spawn --program -- <argv...>'.
# --filter matches name + program basename; --category matches freedesktop
#   categories (Graphics, Office, ... — mainly Linux). Listed does not
#   guarantee launchable (licensing/GPU may still block).
```

file.read:

```
hv file get --session <uuid> <path> [-o file] [--binary]
hv file list --session <uuid> <path> [--recursive] [--limit N]
hv file stat --session <uuid> <path> [--no-follow-symlinks]
```

file.write:

```
hv file put --session <uuid> <local> <remote> [--text|--binary] [--create-parents]
hv file append --session <uuid> <path> [--text S | --stdin | --content-file F] [--binary]
hv file delete --session <uuid> <path> [--recursive]
hv file mkdir --session <uuid> <path> [--parents]
hv file move --session <uuid> <src> <dst> [--overwrite]
hv file copy --session <uuid> <src> <dst> [--overwrite] [--recursive]
```

clipboard.read / clipboard.write:

```
hv clipboard get --session <uuid>
hv clipboard set --session <uuid> [--text S | --stdin]
```

process.read:

```
hv process list --session <uuid> [--name SUBSTR] [--limit N]
hv process get --session <uuid> <pid>
```

window.read:

```
hv window list --session <uuid> [--include-hidden] [--pid PID] [--limit N]
hv window get --session <uuid> <window-id>
```

window.control:

```
hv window focus|minimize|maximize|restore|close --session <uuid> <window-id>
hv window move --session <uuid> <window-id> --display ID --x X --y Y  # ID from 'hv system-info'
hv window resize --session <uuid> <window-id> --width W --height H
```

system.auth (drive the remote machine's interactive session — NOT 'hv auth'):

```
hv desktop login --session <uuid> --username U --password-stdin [--domain D] [--force]  # from the login screen
hv desktop logout --session <uuid> [--force]
hv desktop lock --session <uuid>
hv desktop unlock --session <uuid> --password-stdin   # clear the lock for the logged-in user (no --username)
```

Shell mode rule of thumb: command = a shell line you quoted yourself (the
remote shell re-parses it, so quotes/parens are fragile); program = this exact
binary with these exact args, no shell (use it for precisely-quoted payloads
like python3 -c 'print("x")'); script = a multi-statement interpreter body.

Every write command supports --dry-run (prints the planned request, sends nothing)
and --json (machine-readable envelope). Every write command also takes
--say "&lt;text&gt;" to narrate itself on the remote screen ('hv guide narration').
Actions that open, close, launch or submit something take --wait/--observe
to act and verify in one call ('hv guide wait').
