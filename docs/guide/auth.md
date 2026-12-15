# Authentication

Printed by `hv guide auth`.

hv exchanges an (account_uuid, api_key) pair for a short-lived JWT
via POST /api/auth/api. The JWT is cached in ~/.config/hv/state.yaml
(mode 0600) and reused only for the same account, console URL, and API
key — swap any of the three and hv exchanges again rather than sending
the previous key's token. Credentials resolve in this order, each piece
independently:

```
1. --account-uuid / --api-key flags
2. HV_ACCOUNT_UUID / HV_API_KEY env vars
3. ~/.config/hv/config.yaml
```

If env vars are set, every command works without 'hv auth login' — the
env-var path is the auto-login path. 'hv auth login' exists for the
interactive case; 'hv auth status' verifies the current credentials.
'hv skill status' says whether an installed skill folder matches the
skill built into this hv; 'hv skill update' rewrites it (--all: every
folder hv installed). Both work offline.

Scope the key to what hv needs: "Use automation" (UAUTO), plus "Create
DesktopAgent support links" (CSL) if you use 'hv support'. This matters
most when an AI agent holds the key — a do-everything key hands it console
access it will never use. 'hv auth login' warns before accepting a key
that carries more.

Exit codes:

```
2  no credentials resolvable
3  credentials rejected / capability denied
```
