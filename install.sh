#!/bin/bash
# Claude Code TTS Hook Installer for macOS/Linux

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
HOOK_SCRIPT="$SCRIPT_DIR/hooks/claude-tts-hook.sh"
CLAUDE_DIR="$HOME/.claude"
SETTINGS_FILE="$CLAUDE_DIR/settings.json"
INSTALL_PATH="$HOME/.local/bin/claude-tts-hook.sh"

echo "Installing Claude Code TTS Hook..."

# Create directories
mkdir -p "$HOME/.local/bin"
mkdir -p "$CLAUDE_DIR"

# Copy hook script
cp "$HOOK_SCRIPT" "$INSTALL_PATH"
chmod +x "$INSTALL_PATH"
echo "Installed hook script to: $INSTALL_PATH"

# Configure Claude Code settings
HOOK_CONFIG='{
  "hooks": {
    "PermissionRequest": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "'"$INSTALL_PATH"'"
          }
        ]
      }
    ]
  }
}'

if [ -f "$SETTINGS_FILE" ]; then
    # Merge with existing settings using Python
    python3 << EOF
import json

existing = {}
try:
    with open("$SETTINGS_FILE", "r") as f:
        existing = json.load(f)
except:
    pass

new_hook = {
    "matcher": "",
    "hooks": [{"type": "command", "command": "$INSTALL_PATH"}]
}

if "hooks" not in existing:
    existing["hooks"] = {}
if "PermissionRequest" not in existing["hooks"]:
    existing["hooks"]["PermissionRequest"] = []

# Check if hook already exists
hook_exists = any(
    h.get("hooks", [{}])[0].get("command", "").endswith("claude-tts-hook.sh")
    for h in existing["hooks"]["PermissionRequest"]
)

if not hook_exists:
    existing["hooks"]["PermissionRequest"].append(new_hook)

with open("$SETTINGS_FILE", "w") as f:
    json.dump(existing, f, indent=2)
EOF
    echo "Updated existing settings: $SETTINGS_FILE"
else
    echo "$HOOK_CONFIG" > "$SETTINGS_FILE"
    echo "Created new settings: $SETTINGS_FILE"
fi

echo ""
echo "Installation complete!"
echo ""
echo "The hook will now speak permission requests when using Claude Code."
echo "Restart Claude Code for changes to take effect."
