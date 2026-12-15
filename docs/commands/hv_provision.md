## hv provision

Get the HyperView server install command for new VMs

### Synopsis

Provisioning puts the HyperView server on a VM you create, so hv can drive
it. hv does not create VMs — use your infrastructure tool for that
(OpenTofu/Terraform, gcloud, aws, az, ...) and hand it the install command
from 'hv provision install-command', ideally as first-boot data
(cloud-init / user_data / custom_data / startup-script).

```
hv provision keys [--all]
hv provision install-command --os linux|macos|windows [--key <name|uuid>]
                             [--format command|url|cloud-init]
                             [--os-user <name> --os-password-stdin]
                             [--ttl 1h] [--installs 1] [--ephemeral 2h]
hv provision tokens [--all]
hv provision revoke <token-uuid>
hv provision installs (--key <name|uuid> | --token <uuid>) [--limit 50]
```

The installation key decides who owns the new systems and which folder
they land in. Each install-command mints a provisioning token: an install
URL that works for --ttl and for --installs systems, then stops. Then
'hv systems wait --token &lt;uuid&gt; --online' waits for the systems to
register, and 'hv systems retire --token &lt;uuid&gt; --wait' removes them once
the VMs are destroyed (or --ephemeral does it for you).

The install URL is a credential until the token is spent or expired:
keep it in the VM's startup data, not in chat transcripts, tickets or logs.

Each installer run reports to the console as it goes: 'hv provision
installs' lists the runs (started, failed at a step with the installer's
reason, or registered), and LAST INSTALL in keys/tokens shows the newest.

Keys an admin has marked "automation not allowed" are not listed here and
cannot be used by an API key. See 'hv guide provision'.

Server-side: GET /api/automation/installation-keys,
POST /api/automation/installation-keys/{key}/provisioning-token,
GET and DELETE /api/automation/provisioning-tokens,
GET /api/automation/install-reports.

```
hv provision [flags]
```

### Options

```
  -h, --help   help for provision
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
* [hv provision install-command](hv_provision_install-command.md)	 - Mint a provisioning token and print its install command for one OS
* [hv provision installs](hv_provision_installs.md)	 - List what HyperView server installers reported, per run
* [hv provision keys](hv_provision_keys.md)	 - List the installation keys this API key may use
* [hv provision revoke](hv_provision_revoke.md)	 - Stop a provisioning token installing anything more
* [hv provision tokens](hv_provision_tokens.md)	 - List the provisioning tokens this API key minted

