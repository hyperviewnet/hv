# MCP server

Printed by `hv guide mcp`.

'hv mcp serve' runs the same tool surface as a stdio MCP server,
suitable for any MCP-speaking AI client (Claude Desktop, Codex, Cursor,
Antigravity CLI, etc.). Tool descriptions and the exit-code mapping are the same — the
only difference is the transport.

'hv mcp install --client=&lt;name&gt;' writes the client-specific config
snippet to the right location. Run 'hv mcp install --help' for the
supported clients.

The action tools take the wait/observe mini-syntax as strings, exactly as
the flags do ('hv guide wait'): wait: "window:Save As", observe: "tree",
plus wait_app, wait_timeout_ms, wait_max_depth and observe_max_depth. The standalone
wait tool also takes wait_exact, observe_exact, settle, settle_timeout_ms,
display_id and the image format/width/height. An action tool's say is the
line alone; position and sticky are on the say tool. input_click takes
element/role/app/exact as an alternative to display_id/x/y, as the CLI does.

IMAGES. A capture — the screenshot tool, or an observe of window/screen —
comes back as an MCP image block, not as base64 inside the text. The JSON
beside it still carries width, height, display_id, byte_size, captured_at
and the wait outcome. screen_show takes the same picture and also shows it to
the person in the chat, in apps that support MCP Apps.

TOOLSETS. The whole tool list is re-sent to the model on every request, so
'hv mcp serve --toolsets &lt;list&gt;' offers only the sets you name (default core,
'all' for every set; 'hv mcp install --toolsets' writes the choice into the
client config):

```
core        the 29 tools a task normally needs
files       file append, copy, delete, list, mkdir, move, stat
windows     window close, get, maximize, minimize, move, resize, restore
scripts     exec_program, exec_script, spawn_program, spawn_script
processes   process_list, process_get
desktop     desktop lock, login, logout, unlock
narration   the standalone say tool
misc        inspect, capabilities_list, input_move
hold        input_mouse_down, input_mouse_up, input_key_down, input_key_up, input_release_all — press/release primitives
```

A tool outside the chosen sets is not offered and cannot be called.

HOSTED. Cloud assistants (Claude.ai, Gemini, ChatGPT) do not run hv: the
console hosts the core tools (minus upgrade) behind an OAuth MCP endpoint.
Add https://console.hyperview.net/api/mcp (your console's address followed
by /api/mcp) to the assistant as a custom connector, sign in to the
console when asked, and approve. On the approval page choose a connector
key or let the console create one; a new key reaches the systems and
folders you own and asks for approval on risky actions.
'hv mcp serve' stays the path for local clients and API-key agents.
