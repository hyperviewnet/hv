# Admin work & elevation

Printed by `hv guide admin`.

hv's subsystems do not all run at the same privilege:

- hv exec and hv spawn run as the interactive logged-in user,

```
impersonated. On Windows that is the UAC-filtered (standard) token even
when the user is in Administrators — not elevated, for spawn as for
exec — so admin operations (HKLM policy writes, Set-LocalUser, 'net
accounts', 'msiexec /qn' -> 1625) return Access Denied. On Linux it is
the plain user, with no PTY.
```

- hv screenshot and hv input run at agent privilege and follow the active

```
input desktop — including the Windows UAC Secure Desktop and the
login/lock screen (GNOME Wayland exception below).
```

Elevated work on Windows: launch the target elevated (Start -&gt; "Run as
administrator", or Start-Process -Verb RunAs from exec), then
'hv screenshot' and 'hv input click' the affirmative (Yes) button on the
UAC consent dialog. While it is up, session_state reads locked and the
stderr note fires, but the frame shows the dialog: a consent prompt, not
a lock. Click Yes; do not run 'hv desktop unlock'. Locate the Yes button
from the screenshot rather than assuming a fixed position.

- Non-interactive self-elevation from exec is blocked: 'schtasks /create

```
... /rl HIGHEST' then '/run', or Register-ScheduledTask -RunLevel
Highest, returns Access denied (0x80070005). Use RunAs + the UAC click.
```

- hv input type did not register in the elevated console (conhost)

```
window tested. Bake the command into the elevated launch, redirect its
output to a file, and read it back with 'hv exec -- type <file>'. Keep
input type for GUI controls.
```

- At a login or lock screen hv exec fails with "no interactive user

```
session" (exit 4), but hv screenshot and hv input still work — so you
can drive the login screen itself. GNOME Wayland: without the HyperView
extension running, a locked desktop answers 409 session_locked to both —
'hv desktop unlock', then retry for up to 10 s.
```

Linux: with NOPASSWD sudo, 'sudo -n &lt;cmd&gt;' runs unattended. Otherwise,
when given the password, hv exec --stdin "$PW" -- 'sudo -S &lt;cmd&gt;'. Each
exec is a fresh process with no tty, so send the password every time.
