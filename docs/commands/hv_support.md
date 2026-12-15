## hv support

DesktopAgent support links — temporary, consent-based access to a person's desktop

### Synopsis

Manage DesktopAgent (DA) support links.

Use this when a person needs hands-on help with something on their machine.
A support link is single-use: the person downloads the DA, chooses what to
share, and can revoke access or end the session at any moment. Sessions
start view-only; acting on the desktop requires the person to grant control.
While SHARING, connect_url (a secret) is a browser view beside the session.

Typical flow:

```
hv support create --label "Jane / ticket 4821"   # prints user_url
# send user_url to the person, then:
hv support wait <link-uuid> --start-session      # blocks until SHARING
hv screenshot --session <uuid> --output screen.png
# need to act? explain why, then raise the consent prompt:
hv support request-control --session <uuid>
# done acting / done helping:
hv support release-control --session <uuid>
hv support end <link-uuid>                       # agent closes + deletes itself
```

```
hv support [flags]
```

### Options

```
  -h, --help   help for support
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

* [hv](hv.md)	 - HyperView command-line interface
* [hv support create](hv_support_create.md)	 - Create a DesktopAgent support link
* [hv support end](hv_support_end.md)	 - End a live support session (the agent closes and deletes itself)
* [hv support list](hv_support_list.md)	 - List this API key's support links (newest first)
* [hv support release-control](hv_support_release-control.md)	 - Hand control back to the person (session returns to view-only)
* [hv support request-control](hv_support_request-control.md)	 - Ask the person for control (Allow/Deny prompt on their screen)
* [hv support revoke](hv_support_revoke.md)	 - Revoke an unused support link
* [hv support status](hv_support_status.md)	 - Show a support link's current status
* [hv support wait](hv_support_wait.md)	 - Block until the person starts sharing, then print the system UUID

