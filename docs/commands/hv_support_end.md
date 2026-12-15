## hv support end

End a live support session (the agent closes and deletes itself)

### Synopsis

End a live (SHARING) support session. The person sees a short closing
notice on their screen, then the agent exits and deletes itself.

Eventually consistent: the response still shows the current status — keep
polling 'hv support status &lt;link-uuid&gt;' until it reads ENDED. Unused links
(PENDING/CLAIMED) are cancelled with 'hv support revoke' instead. This is
not 'hv session end', which closes only your automation session and leaves
the person's agent running.

Needs the DesktopAgent from server 4.0.8.0+; older agents exit 78.

Server-side: POST /api/automation/support-link/{uuid}/end.

```
hv support end <link-uuid> [flags]
```

### Options

```
  -h, --help   help for end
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

