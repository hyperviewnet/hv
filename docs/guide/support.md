# DesktopAgent support sessions

Printed by `hv guide support`.

hv support runs consent-based help sessions on an end user's machine
via DesktopAgent (DA) — a single-use, self-deleting agent the person
downloads and controls. This is the ONLY way to reach a machine the
account does not already manage; never suggest installing the full
HyperView server on an end user's computer.

The flow:

```
hv support create --label "Jane D — ticket #4821"
    -> prints user_url (send it to the person, only them) + the link uuid
hv support wait <link-uuid> --start-session
    -> polls until they install + choose what to share (status SHARING),
       then opens an automation session on their machine and prints its uuid
hv screenshot --session <uuid> --output screen.png
```

While SHARING, connect_url opens their session in a browser: a bearer
secret, never share it. agent_url is the console's Remote support page.

Consent model — two gates, both owned by the person:

```
1. Sharing: nothing works until the link reaches SHARING.
2. Control: sessions start VIEW_ONLY (screenshot, system-info, ui read,
   window/process list, apps, file get, clipboard get). Acting — input,
   exec/spawn, file put, clipboard set, window control — needs granted
   control. Explain why you need it, then 'hv support request-control':
   an Allow/Deny prompt appears on their screen; a grant flips the mode
   to CONTROL (never re-prompt after a deny). 'hv capabilities check'
   shows the mode and what unlocks after control. Hand control back with
   'hv support release-control' when done acting.
```

Session control (agent must be server 4.0.8.0+; older agents exit 78):

```
hv support request-control --session <uuid>
                             raise the consent prompt; returns immediately
hv support release-control --session <uuid>
                             back to view-only, no prompt
hv support end <link-uuid>   agent shows a closing notice, exits, deletes
                             itself; poll status until ENDED
```

DA-specific errors:

```
ERR_AUTOMATION_VIEW_ONLY (exit 3)        needs control -> explain, then
                                         'hv support request-control'; don't retry
ERR_AUTOMATION_DA_SESSION_ENDED (exit 4) they ended it; agent deleted itself;
                                         only a new link (and their ask) reaches them again
ERR_AUTOMATION_DA_NOT_SHARING (exit 1)   consent not complete -> hv support wait
```

Etiquette: guide verbally while watching before taking control; narrate what
you are doing on their screen (--say on the action, or 'hv say' for a phase —
'hv guide narration'), and give 'hv support request-control' a --reason so the
consent dialog says why; stay on the task they asked about; release control
when you stop acting (a --say on release-control makes the handover visible);
when done helping, 'hv support end &lt;link-uuid&gt;' closes their agent
('hv session end' alone leaves it running). hv desktop
login/logout/lock/unlock never applies to DA sessions (the person is
present by definition).

Links are single-use, expire unused in 24h, and can be cancelled with
'hv support revoke &lt;link-uuid&gt;' while unused.
