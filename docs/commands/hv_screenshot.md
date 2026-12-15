## hv screenshot

Capture a screenshot from a remote system

### Synopsis

Capture a screenshot of a display or window on the remote system.

```
hv screenshot --session <uuid>                # single-display box: no target needed
hv screenshot --session <uuid> --display <id> --output shot.png
hv screenshot --session <uuid> --window <id> --output - > shot.webp  # raw bytes to stdout
hv screenshot --session <uuid> --region 100,80,400,300  # crop before scale/encode
hv screenshot --session <uuid> --json  # full envelope including base64-encoded image
```

Target selection: at most one of --display or --window. With neither, the
server captures the sole active display; a multi-display box returns an
ambiguity error listing the candidate ids (exit 1,
ERR_AUTOMATION_DISPLAY_AMBIGUOUS). --display takes an OS display id (list
ids with 'hv system-info'; exactly one display is primary and listed
first) — there is no implicit 0.

--region x,y,w,h crops an image-local rectangle ((0,0) = top-left of the
captured frame, for both display and window captures) before any scaling.
Out-of-bounds or zero-area regions are rejected.

The response carries session_state (logged_in | locked | logged_out |
unknown) read atomically with the frame — so a black frame from a locked
session is self-describing — and display_power (DPMS) where the server
reports it. Non-nominal values are noted on stderr; --json has both fields.
On Windows the UAC Secure Desktop also reads locked: it is captured, and its
consent dialog is answered with 'hv input click', not unlocked ('hv guide admin').
GNOME Wayland: while the HyperView extension is not running, a locked desktop
answers 409 session_locked — 'hv desktop unlock', then retry for up to 10 s.

The pointer is drawn into the frame (server 4.3.26.0+); --no-cursor leaves
it out. cursor: none without --no-cursor (no pointer reported, or outside
the frame) is noted on stderr.

The narration bar ('hv say') is left out of the frame by default;
--include-narration keeps it in (server 4.3.28.0+).

Output:

```
(default)        write the image to a temp file and print its path to stdout
--output <path>  write to that file; when --format is omitted the file
                 extension picks the format (.png / .jpg / .webp)
--output -       stream raw image bytes to stdout (pair with a redirect)
```

Image format is set by --format (default: webp), or inferred from the
--output extension when --format is omitted.

Capabilities required: screen.read.

```
hv screenshot [flags]
```

### Options

```
      --display int         display ID to capture (default: auto-resolve the sole display; mutually exclusive with --window) (default -1)
      --format string       image format: png | jpeg | webp (default: webp, or inferred from --output extension)
      --height int          target height in pixels
  -h, --help                help for screenshot
      --include-narration   keep the narration bar (caption) in the image; it is left out by default (server 4.3.28.0+, older systems exit 78)
      --intent string       what you expect to see in this screenshot, one line (recorded on the session's action log and shown to reviewers as your stated claim)
      --no-cursor           leave the mouse pointer out of the frame (server 4.3.26.0+)
  -o, --output string       destination file, or '-' for raw bytes on stdout (default: a temp file whose path is printed)
      --quality int         JPEG/WebP quality 1-100 (ignored for PNG)
      --region string       crop rectangle "x,y,w,h" in image-local pixels, applied before scaling
      --session string      session UUID to target (required; printed by 'hv session start')
      --width int           target width in pixels (aspect ratio preserved)
      --window string       window id, or a title (resolved with window list) to capture (mutually exclusive with --display)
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

