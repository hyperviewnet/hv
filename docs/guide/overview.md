# Overview

Printed by `hv guide overview`.

hv is the HyperView CLI. It controls remote systems registered with
your HyperView account — screenshots, mouse/keyboard input, shell exec,
file transfer, window and process inspection — over the automation API.

Three things every command needs:

```
1. Credentials (account_uuid + api_key). Resolved from flag > env > config file.
2. A session — an "open connection" to a specific system. Use 'hv session start'.
3. The right capabilities granted on that session. See 'hv guide capabilities'.
```

Run 'hv guide &lt;topic&gt;' for any of:

```
overview, auth, sessions, capabilities, approvals, actions, wait,
narration, workflows, provision, admin, support, output, mcp
```

For helping a person on their own machine (not a managed system), see
'hv guide support' — consent-based DesktopAgent sessions via 'hv support'.

'hv upgrade' installs the console's recommended hv (no credentials);
'hv upgrade --check' only reports.
