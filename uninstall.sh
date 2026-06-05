#!/usr/bin/env bash
#
# uninstall.sh — undo setup.sh. Removes the stored key and helper, and
# clears "apiKeyHelper" from Claude Code's settings.json.
#
set -euo pipefail

CLAUDE_DIR="$HOME/.claude"
KEY_FILE="$CLAUDE_DIR/anthropic-api-key"
HELPER="$CLAUDE_DIR/api-key-helper.sh"
SETTINGS="$CLAUDE_DIR/settings.json"

rm -f "$KEY_FILE" "$HELPER"

if [ -f "$SETTINGS" ]; then
  node -e '
  const fs = require("fs");
  const p = process.argv[1];
  let s = {};
  try { s = JSON.parse(fs.readFileSync(p, "utf8")); } catch (e) { s = {}; }
  delete s.apiKeyHelper;
  fs.writeFileSync(p, JSON.stringify(s, null, 2) + "\n");
  ' "$SETTINGS"
fi

echo "Removed the stored key, the helper, and the apiKeyHelper setting."
echo "Claude Code will fall back to your normal login next time."
