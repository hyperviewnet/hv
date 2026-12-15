## hv file

Transfer, inspect, and manage files on a remote system

### Synopsis

Read, write, and manage files on the remote system.

```
hv file get --session <uuid>    <remote-path> [--output <local-path>] [--binary]
hv file put --session <uuid>    <local-path> <remote-path> [--text | --binary] [--create-parents]
hv file list --session <uuid>   <remote-path> [--recursive] [--limit N] [--json]
hv file stat --session <uuid>   <remote-path> [--no-follow-symlinks] [--json]
hv file append --session <uuid> <remote-path> [--text <s> | --stdin | --content-file <f>] [--binary]
hv file delete --session <uuid> <remote-path> [--recursive]
hv file mkdir --session <uuid>  <remote-path> [--parents]
hv file move --session <uuid>   <source> <destination> [--overwrite]
hv file copy --session <uuid>   <source> <destination> [--overwrite] [--recursive]
```

The console carries at most 10 MiB of file data per call. get reads a
larger file in 8 MiB binary chunks until eof, and fails (exit 8) rather
than save a short read; put sends a file over 4 MiB as binary 4 MiB chunks
(a write, then appends) with progress on stderr, stopping at the first
failed chunk.

--say "&lt;text&gt;" on a write verb puts that line on the remote screen while the
operation runs (needs ui.notify — 'hv guide narration').

Capabilities required: file.read for get/list/stat, file.write for the rest.

If the capability policy sets file.write to Guardian or Human approval,
the write needs approval and exits 9 without running. Re-run it with
--request-approval (plus --approval-reason "&lt;why&gt;") to ask for approval
of that exact operation — the account's guardian or a person decides,
seeing the path and the content's size and digest, never the body — then
re-run the command unchanged once it is approved.

```
hv file [flags]
```

### Options

```
  -h, --help   help for file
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
* [hv file append](hv_file_append.md)	 - Append content to a remote file
* [hv file copy](hv_file_copy.md)	 - Copy a remote path
* [hv file delete](hv_file_delete.md)	 - Delete a remote file or directory
* [hv file get](hv_file_get.md)	 - Read a remote file
* [hv file list](hv_file_list.md)	 - List a remote directory
* [hv file mkdir](hv_file_mkdir.md)	 - Create a directory on the remote system
* [hv file move](hv_file_move.md)	 - Move/rename a remote path
* [hv file put](hv_file_put.md)	 - Upload a local file to the remote system
* [hv file stat](hv_file_stat.md)	 - Show metadata for a remote path

