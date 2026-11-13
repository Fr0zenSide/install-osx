#!/usr/bin/env bash
# Install the Claude Code status line (context bar, model, cost, rate limits,
# subagent count, branch) from this repo.
#
# - Links ~/.claude/statusline.sh to app-configs/claude-code/statusline.sh, so
#   an edit to the live script is an edit to the repo copy.
# - Sets the `statusLine` key in ~/.claude/settings.json with jq, leaving every
#   other setting untouched (the file is created if missing).
#
# Deliberately NOT stowed with dotfiles/: on a fresh Mac `stow` would fold the
# whole ~/.claude directory into this public repo, and Claude Code would then
# write its sessions and settings here.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$REPO/app-configs/claude-code/statusline.sh"
CLAUDE_DIR="$HOME/.claude"
SETTINGS="$CLAUDE_DIR/settings.json"

command -v jq >/dev/null 2>&1 || brew install jq
mkdir -p "$CLAUDE_DIR"

ln -sfn "$SRC" "$CLAUDE_DIR/statusline.sh"
chmod +x "$SRC"

[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
tmp="$(mktemp "$CLAUDE_DIR/settings.json.XXXXXX")"
jq '.statusLine = {"type": "command", "command": "~/.claude/statusline.sh", "padding": 2, "refreshInterval": 10}' \
  "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"

echo "Claude Code status line installed: $CLAUDE_DIR/statusline.sh -> $SRC"
