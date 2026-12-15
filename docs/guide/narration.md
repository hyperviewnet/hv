# Narration — telling the person what you are doing

Printed by `hv guide narration`.

A person may be sitting in front of the system you are driving. The
narration bar is where you talk to them: one short line, drawn on their
screen by the server, saying what is happening right now.

Two ways to put a line up, and the difference matters:

```
# riding along with the action it describes — preferred
hv input click --session <uuid> 512,300 --say "Clicking Save now"
hv exec --session <uuid> --say "Restarting the print spooler" -- systemctl restart cups

# standing on its own, for a phase of work
hv say --session <uuid> "Reviewing your network configuration…"
hv say --session <uuid> --clear
```

--say is available on every action command that changes something (input,
exec, spawn, file writes, window control, clipboard set, desktop
login/logout/lock/unlock, support release-control). It travels in the same
request as the action, so the line and the thing it describes cannot drift
apart — the message never appears for an action that did not run. Reach for
'hv say' only for something no single call covers ("now checking the logs").

ONE SLOT. The bar holds a single message: a new one replaces the previous,
and there is no history. Nobody scrolls back, so write each line to stand
alone.

```
--say-position / --position   top-left | top-center | top-right |
                              bottom-left | bottom-center | bottom-right
                              (omit to leave the bar where it is)
--say-sticky / --sticky       stays up until replaced or cleared
--duration <ms>               1000-60000 ('hv say' only; default ~8s)
hv say --session <uuid> --clear
                              takes the current message down
```

Sticky is for work that outlasts one call ("Installing the driver — this
takes a minute"). Always pair it with a later message or
'hv say --session &lt;uuid&gt; --clear', or you leave a stale line on someone's
screen.

Text is plain (no markup) and capped at 200 characters — the CLI rejects a
longer one before sending.

WHEN IT DOES NOT SHOW. Narration needs the ui.notify capability
('hv capabilities check'). It is view-only, so it never requires control —
you can narrate a DesktopAgent session before asking for anything. It also
needs server 4.3.1.0+: an older system runs the action normally, reports
message_displayed=false in the result (the CLI prints "narration not
shown"), and exits 78 for a standalone 'hv say'. Treat that as "they cannot
see me" and say it another way, not as a failed action.

ASKING FOR CONTROL. The consent dialog has its own line — the only text the
person reads while deciding:

```
hv support request-control --session <uuid> --reason "I need control to update your printer driver"
```

Same 200-character cap. Older agents show the prompt without it.

The bar is left out of your screenshots by default, so do not go looking for
it there; 'hv screenshot --include-narration' (server 4.3.28.0+) keeps it in,
for showing the person what they saw. It does show up in 'hv ui tree'
as a panel named "HyperView Assistant" — that is your own message; ignore it
rather than clicking it.
