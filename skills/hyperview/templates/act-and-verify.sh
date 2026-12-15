#!/usr/bin/env bash
# act-and-verify.sh — the core loop against a HyperView system:
# know the state → act with --wait/--observe → read the result.
#
# Usage: ./act-and-verify.sh <system-uuid-or-name>
#
# Checks what is in front with 'hv window list' (not a screenshot), launches the
# app only when it is not focused, presses a shortcut with a wait that names
# what "done" looks like, and decides from the JSON that call returned. A click
# by accessibility name (hv input click --session <uuid> --element NAME) takes
# the same --wait/--observe flags. Adapt the settings below to your task. Reads
# --json with jq.

set -euo pipefail

SYSTEM="${1:?usage: act-and-verify.sh <system-uuid-or-name>}"

APP="writer"                # window: predicate — a title or process substring
LAUNCH=(soffice --writer)   # how to start the app when it is not in front
KEY="s"                     # the shortcut that opens the dialog: Ctrl+Shift+S, Save As
MODIFIERS="ctrl,shift"
DIALOG="Save"               # the window that means the shortcut worked

command -v jq >/dev/null || { echo "This example needs jq." >&2; exit 1; }

# Confirm we're authenticated before doing anything.
hv auth status >/dev/null || { echo "Not authenticated — run 'hv auth login' first." >&2; exit 1; }

# Open a session and keep its uuid: there is no default session, so every
# command below names it with --session "$SESSION".
SESSION="$(hv session start "$SYSTEM" --task "act-and-verify example" --json | jq -r '.data.session_uuid // empty')"
[ -n "$SESSION" ] || { echo "Failed to start session." >&2; exit 1; }
trap 'hv session end "$SESSION" >/dev/null 2>&1 || true' EXIT

# Confirm the capabilities we intend to use are granted.
hv capabilities check --session "$SESSION"

# Know the state: the pid of the focused window, if it is the app's. The chord
# below passes it as --if-active-pid, so it is refused if focus moves meanwhile.
focused_pid() {
  hv window list --session "$SESSION" --json | jq -r --arg app "$APP" '
    [.data.windows[] | select(.is_focused)
     | select((.title + " " + .process) | ascii_downcase | contains($app | ascii_downcase))
     | .pid][0] // empty'
}

PID="$(focused_pid)"
if [ -z "$PID" ]; then
  # Not in front: launch it and wait for its window in the same call. The
  # observation is the window's accessibility tree, not a screenshot.
  hv spawn --session "$SESSION" --program --wait "window:$APP" --wait-timeout-ms 15000 --observe tree -- "${LAUNCH[@]}"
  PID="$(focused_pid)"
  [ -n "$PID" ] || { echo "No focused $APP window after the launch." >&2; exit 1; }
fi

# Act and verify in one call: press the chord, wait for the dialog (a predicate
# that means done, not stable), and observe the window list.
RESULT="$(hv input key --session "$SESSION" --key "$KEY" --modifiers "$MODIFIERS" --if-active-pid "$PID" \
  --wait "window:$DIALOG" --observe windows --json)"

# Read the result: decide from this JSON, without another call. A wait that
# times out still exits 0, so check matched rather than the exit status.
FRONT="$(jq -r '[.data.observe.windows[]? | select(.is_focused) | .title][0] // empty' <<<"$RESULT")"
if [ "$(jq -r '.data.wait.matched' <<<"$RESULT")" != true ]; then
  echo "No $DIALOG window ($(jq -r '.data.wait.reason // "timeout"' <<<"$RESULT")); in front: ${FRONT:-nothing}." >&2
  exit 1
fi
echo "$DIALOG is open; in front: $FRONT"

# Read back the focused control (the dialog's filename entry). Still no screenshot.
hv ui get-text --session "$SESSION" --focused || true

# Leave the system as we found it: close the dialog and wait for it to go.
hv input key --session "$SESSION" --key Escape --wait "gone:window:$DIALOG" >/dev/null

echo "Done. Session $SESSION will be closed on exit."
