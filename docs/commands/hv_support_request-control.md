## hv support request-control

Ask the person for control (Allow/Deny prompt on their screen)

### Synopsis

Show the control-consent prompt on the person's screen and return
immediately — this never waits for their answer.

--reason "&lt;why&gt;" is shown inside the prompt itself, so the person reads why
you need control at the moment they decide. Say it out loud too; the prompt
carries nothing else. Allowing flips the session's mode to CONTROL (watch
'hv capabilities check'); denying changes nothing — do not
re-prompt after a deny unless the person asks. Running this again while the
prompt is still open is harmless (no second prompt appears).

Needs the DesktopAgent from server 4.0.8.0+; older agents exit 78. A
--reason needs 4.3.1.0+; older agents show the prompt without it.

Server-side: POST /api/automation/session/{uuid}/connect-mode-request.

```
hv support request-control [flags]
```

### Options

```
  -h, --help             help for request-control
      --intent string    free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --reason string    Shown to the person in the consent dialog — say why you need control (≤200 chars)
      --session string   session UUID to target (required; printed by 'hv session start')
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

* [hv support](hv_support.md)	 - DesktopAgent support links — temporary, consent-based access to a person's desktop

