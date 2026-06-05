#!/usr/bin/env bash
#
# setup.sh — point Claude Code at a billed Anthropic API key, with no prompts.
#
# What it does:
#   1. Asks you to paste your Anthropic API key (input is hidden).
#   2. Saves it to a file only you can read (~/.claude/anthropic-api-key, chmod 600).
#   3. Writes a tiny helper script that prints that key.
#   4. Points Claude Code's settings at that helper via "apiKeyHelper".
#
# Why apiKeyHelper instead of ANTHROPIC_API_KEY:
#   - When the key comes from a helper script, Claude Code uses it SILENTLY.
#     There is no "Do you want to use this API key? (yes/no)" prompt.
#   - It also takes precedence over a logged-in Claude.ai subscription, so all
#     usage is billed to this API key's credits.
#
# After running this, you just type:  claude
#
set -euo pipefail

CLAUDE_DIR="$HOME/.claude"
KEY_FILE="$CLAUDE_DIR/anthropic-api-key"
HELPER="$CLAUDE_DIR/api-key-helper.sh"
SETTINGS="$CLAUDE_DIR/settings.json"

bold() { printf '\033[1m%s\033[0m\n' "$1"; }
green() { printf '\033[32m%s\033[0m\n' "$1"; }
yellow() { printf '\033[33m%s\033[0m\n' "$1"; }
red() { printf '\033[31m%s\033[0m\n' "$1" >&2; }

mkdir -p "$CLAUDE_DIR"

bold "Claude Code — API key setup"
echo

# --- 1. read the key (hidden input) ---------------------------------------
printf 'Paste your Anthropic API key (it stays hidden), then press Enter:\n> '
read -rs API_KEY
echo
echo

# trim accidental surrounding whitespace
API_KEY="$(printf '%s' "$API_KEY" | tr -d '[:space:]')"

if [ -z "$API_KEY" ]; then
  red "No key entered. Nothing changed."
  exit 1
fi

case "$API_KEY" in
  sk-ant-*) : ;;
  *)
    red "That doesn't look like an Anthropic API key (it should start with 'sk-ant-')."
    red "Nothing changed."
    exit 1
    ;;
esac

# --- 2. store the key, locked down ----------------------------------------
printf '%s' "$API_KEY" > "$KEY_FILE"
chmod 600 "$KEY_FILE"

# --- 3. helper script that prints the key ---------------------------------
cat > "$HELPER" <<EOF
#!/usr/bin/env bash
cat "$KEY_FILE"
EOF
chmod 700 "$HELPER"

# --- 4. wire it into settings.json (merge, don't clobber) -----------------
# Claude Code requires Node, so node is guaranteed to be available here.
if [ -f "$SETTINGS" ]; then
  cp "$SETTINGS" "$SETTINGS.bak.$$" 2>/dev/null || true
fi

node -e '
const fs = require("fs");
const [settingsPath, helperPath] = process.argv.slice(1);
let settings = {};
if (fs.existsSync(settingsPath)) {
  try {
    settings = JSON.parse(fs.readFileSync(settingsPath, "utf8"));
  } catch (e) {
    // invalid/empty JSON — a .bak was already made above; start clean
    settings = {};
  }
}
settings.apiKeyHelper = helperPath;
fs.writeFileSync(settingsPath, JSON.stringify(settings, null, 2) + "\n");
' "$SETTINGS" "$HELPER"

# --- 5. warn about a shadowing env var ------------------------------------
# ANTHROPIC_API_KEY in the environment outranks apiKeyHelper and can re-trigger
# the approval prompt, so flag it if present.
WARNED=0
if [ -n "${ANTHROPIC_API_KEY:-}" ]; then
  yellow "Heads up: ANTHROPIC_API_KEY is set in your current shell."
  yellow "It overrides this setup. Remove it so the silent helper is used:"
  yellow "  - delete any 'export ANTHROPIC_API_KEY=...' line from ~/.zshrc or ~/.bashrc"
  yellow "  - then run:  unset ANTHROPIC_API_KEY   (or open a new terminal)"
  echo
  WARNED=1
fi
for rc in "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.profile"; do
  if [ -f "$rc" ] && grep -q 'ANTHROPIC_API_KEY' "$rc" 2>/dev/null; then
    yellow "Found an ANTHROPIC_API_KEY line in $rc — remove it (see above)."
    WARNED=1
  fi
done
[ "$WARNED" -eq 1 ] && echo

# --- done -----------------------------------------------------------------
green "Done. Your key is wired into Claude Code."
echo
echo "Key file:   $KEY_FILE   (only you can read it)"
echo "Helper:     $HELPER"
echo "Settings:   $SETTINGS   (apiKeyHelper set)"
echo
bold "Now just run:  claude"
echo "No yes/no prompt — it uses this API key automatically."
