## hv systems list

List systems within the API key's allowed scope

### Synopsis

List systems within the API key's allowed scope.

Default output is a table with alias (or host_name), host name, full
UUID, status, folder path, IP, online flag, and last heartbeat. NAME is
the alias when one is set, so the HOST column is the only place the
host name appears for aliased systems. --json passes through the
backend's SystemListResponse shape so scripts can rely on the
documented contract.

A page from the backend holds at most 50 systems; this command follows
the cursor and prints every match, so "no match" means no match in the
account rather than none in the first 50. --limit caps the total.

Finding one system in a large account:

```
--name      case-insensitive SUBSTRING across host name / FQDN / alias /
            IP — use it when you only remember part of the name.
--ip/--host EXACT match (--host: host name or FQDN, case-insensitive) —
            usually pinpoint one.
--owner     that owner's systems (user UUID or email).
--tag       narrow by tag; repeat to require several (AND-combined).
--os        reduce by platform (linux | windows).
```

All filters AND-combine with each other and with --folder/--online-only.

```
hv systems list --ip 10.0.0.42
hv systems list --host BUILD-BOX-1 --online-only
hv systems list --owner jane@example.com --tag role:db --tag env:prod
hv systems list --os windows
```

```
hv systems list [flags]
```

### Options

```
      --folder string     filter by folder UUID
  -h, --help              help for list
      --host string       exact host name or FQDN (case-insensitive)
      --ip string         exact IPv4 match
      --limit int         max systems to return (0 = every match; pages are followed automatically)
      --name string       case-insensitive substring across host name / FQDN / alias / IP
      --online-only       only show systems currently online
      --os string         OS family: linux | windows
      --owner string      owner's user UUID or email
      --tag stringArray   tag as "name" or "name:value" (repeatable; AND-combined)
      --type string       system flavor: server | desktop-agent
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

* [hv systems](hv_systems.md)	 - List and look up systems in your HyperView account

