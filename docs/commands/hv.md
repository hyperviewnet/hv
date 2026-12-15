## hv

HyperView command-line interface

### Synopsis

hv controls remote systems registered with the user's HyperView account —
screenshots, mouse/keyboard input, shell exec, file transfer, window and
process inspection — and exposes the same surface as an embedded MCP
server for AI clients that prefer MCP over shelling out.

Run "hv guide" for an AI-optimized overview, or "hv &lt;command&gt; --help"
for per-command depth. "hv auth status" verifies your credentials.

Output contract (stable; US-008):

```
--json success envelope:  {"data": <result>, "version": "1"}
--json error envelope:    {"error": {"code": "...", "message": "...",
                                     "details": {}}, "exit_code": <n>}
Pin a specific schema with --output-schema (current: 1).
```

Exit codes:

```
  0  success
  1  user error          (unknown command / invalid argument / ambiguous match)
  2  no credentials      (run 'hv auth login' or set HV_ACCOUNT_UUID + HV_API_KEY)
  3  auth rejected       (capability denied / 401 / 403)
  4  no session          (no --session given)
  5  not found           (system or session UUID does not resolve)
  6  backend error       (5xx)
  7  network error       (connection refused / timeout / DNS)
  8  integrity error     (checksum mismatch — used by install scripts)
  9  approval required   (the account's guardian or a person must approve — 'hv approvals request')
 10  this hv version is disabled or unknown on the console; run 'hv upgrade'
 11  outcome unknown     (an action was sent, no answer came back; it may or may
                          not have run — check the system before repeating it)
 78  feature not yet implemented (BSD EX_TEMPFAIL)
124  remote timeout      (exec outlived its timeout and may still run; --until-success ran out)
```

```
hv [flags]
```

### Options

```
      --account-uuid string    HyperView account UUID (overrides HV_ACCOUNT_UUID env and config file)
      --api-key string         HyperView API key (overrides HV_API_KEY env and config file)
      --console-url string     HyperView console origin (overrides HV_CONSOLE_URL env and config file; default https://console.hyperview.net)
      --dry-run                for write commands: print the planned request and exit 0 (no network call)
  -h, --help                   help for hv
      --json                   machine-readable JSON output
      --output-schema string   pin the --json output schema version (current: 1) (default "1")
      --verbose                verbose request logging (credentials always redacted)
  -v, --version                print version information (honors --json)
```

### SEE ALSO

* [hv approvals](hv_approvals.md)	 - Request and track approval for gated capabilities
* [hv apps](hv_apps.md)	 - Discover launchable applications on a remote system
* [hv auth](hv_auth.md)	 - Manage HyperView credentials
* [hv capabilities](hv_capabilities.md)	 - Inspect the automation capability catalog
* [hv clipboard](hv_clipboard.md)	 - Read and write the remote clipboard
* [hv desktop](hv_desktop.md)	 - Log in/out and lock the interactive session on a remote system
* [hv examples](hv_examples.md)	 - Show curated example invocations
* [hv exec](hv_exec.md)	 - Run a command, program, or script on a remote system
* [hv file](hv_file.md)	 - Transfer, inspect, and manage files on a remote system
* [hv guide](hv_guide.md)	 - Show the AI-optimized hv overview
* [hv input](hv_input.md)	 - Send mouse and keyboard input to a remote system
* [hv inspect](hv_inspect.md)	 - Probe a system: OS, displays, active window, capabilities
* [hv mcp](hv_mcp.md)	 - Embedded MCP server and client config installer
* [hv process](hv_process.md)	 - List and query processes on a remote system
* [hv provision](hv_provision.md)	 - Get the HyperView server install command for new VMs
* [hv say](hv_say.md)	 - Show a message on the remote screen (or clear it)
* [hv screenshot](hv_screenshot.md)	 - Capture a screenshot from a remote system
* [hv session](hv_session.md)	 - Manage automation sessions
* [hv skill](hv_skill.md)	 - Install the HyperView skill into AI client instructions/skills
* [hv spawn](hv_spawn.md)	 - Launch a process on a remote system without waiting (returns its PID)
* [hv support](hv_support.md)	 - DesktopAgent support links — temporary, consent-based access to a person's desktop
* [hv system-info](hv_system-info.md)	 - Fetch a live system-info snapshot for a session
* [hv systems](hv_systems.md)	 - List and look up systems in your HyperView account
* [hv ui](hv_ui.md)	 - Find and read on-screen UI elements via the accessibility tree
* [hv upgrade](hv_upgrade.md)	 - Install the console's recommended hv over this one
* [hv version](hv_version.md)	 - Print version information
* [hv wait](hv_wait.md)	 - Wait for a window, element or text, then observe — without acting
* [hv window](hv_window.md)	 - List and control windows on a remote system

