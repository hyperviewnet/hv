## hv ui find

Find UI elements by name and/or role

### Synopsis

Search the accessibility tree for elements matching --name and/or --role.
At least one of the two is required.

```
hv ui find --session <uuid> --name "save as"  # matches "Save As…"
hv ui find --session <uuid> --name "Save As" --exact  # byte-for-byte only
hv ui find --session <uuid> --role button --app soffice  # all buttons of one app
hv ui find --session <uuid> --name 9 --role push_button --limit 1
```

--name is matched forgivingly: case, runs of whitespace, a trailing
ellipsis (… or ...) and mnemonic markers (Save _As, &Save) are ignored, and
only the best rank present is returned — exact, else prefix, else
substring. The MATCH column says which rank each element reached; --exact
compares the name (and --app) byte for byte instead.

Scope with --app (a case-insensitive substring of the process or executable
name — msedge, firefox, soffice — not the window title; on Windows only the
app's first top-level window is searched) or --window (a window id from
'hv window list'); default is the whole desktop. Menu items are exposed
without opening the menu first.

Matches that aren't on screen (off-screen, zero-area, …) are listed under
HIDDEN with the server's reason (4.3.37.0+); --include-hidden returns them
with the rest. When --window matches no frame the server searches the whole
application and a note says so.

Roles: button, toggle_button, check_box, radio_button, combo_box, edit, text, label, image, menu, menu_bar, menu_item, check_menu_item, radio_menu_item, list, list_item, tab, tab_item, tree, tree_item, table, table_cell, tool_bar, status_bar, title_bar, scroll_bar, slider, spinner, progress_bar, separator, group, panel, window, frame, dialog, document, hyperlink, unknown. Platform synonyms
(push_button, menuitem, checkbox, textbox, …) are accepted too; an unknown
role is refused by the server with the full list of accepted names.

```
hv ui find [flags]
```

### Options

```
      --app string       only search this application: case-insensitive substring of the process or executable name (msedge, firefox, soffice), not the window title. On Windows only the app's first top-level window is searched; pass --window <id> for another
      --exact            match --name and --app byte for byte instead of forgivingly
  -h, --help             help for find
      --include-hidden   also return elements that are not on screen (listed under HIDDEN by default, with the reason)
      --intent string    free-text note recorded on the session's action log — shown to reviewers as your stated claim about this call
      --limit int        max matches to return (1-200, server default applies when unset)
      --name string      element name to match (forgiving; see --exact)
      --role string      role to match: a normalized role or a platform synonym (see --help)
      --session string   session UUID to target (required; printed by 'hv session start')
      --window string    scope to this window: window id, or a title (resolved with window list)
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

* [hv ui](hv_ui.md)	 - Find and read on-screen UI elements via the accessibility tree

