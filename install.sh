#!/usr/bin/env bash
# Installs everything the shortcuts need. Safe to run again.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HAMMERSPOON_CONFIG="$HOME/.hammerspoon/init.lua"

if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew is not installed. Install it from https://brew.sh and run this script again." >&2
  exit 1
fi

if brew list --cask hammerspoon >/dev/null 2>&1; then
  echo "Hammerspoon: already installed."
else
  brew install --cask hammerspoon
fi

if brew list nightlight >/dev/null 2>&1; then
  echo "nightlight: already installed."
else
  brew install smudge/smudge/nightlight
fi

# A symlink means edits in this repo apply on the next Hammerspoon reload.
mkdir -p "$(dirname "$HAMMERSPOON_CONFIG")"
if [ -L "$HAMMERSPOON_CONFIG" ] && [ "$(readlink "$HAMMERSPOON_CONFIG")" = "$REPO_DIR/init.lua" ]; then
  echo "Config: already linked."
else
  if [ -e "$HAMMERSPOON_CONFIG" ] || [ -L "$HAMMERSPOON_CONFIG" ]; then
    backup="$HAMMERSPOON_CONFIG.backup.$(date +%Y%m%d%H%M%S)"
    mv "$HAMMERSPOON_CONFIG" "$backup"
    echo "Config: moved your old init.lua to $backup"
  fi
  ln -s "$REPO_DIR/init.lua" "$HAMMERSPOON_CONFIG"
  echo "Config: linked $HAMMERSPOON_CONFIG -> $REPO_DIR/init.lua"
fi

# The SwiftBar menu is optional: it needs SwiftBar and its plugin folder.
SWIFTBAR_PLUGIN_DIR="$(defaults read com.ameba.SwiftBar PluginDirectory 2>/dev/null || true)"
if [ -n "$SWIFTBAR_PLUGIN_DIR" ] && [ -d "$SWIFTBAR_PLUGIN_DIR" ]; then
  ln -sf "$REPO_DIR/macbook-backlight.1h.sh" "$SWIFTBAR_PLUGIN_DIR/macbook-backlight.1h.sh"
  echo "SwiftBar: linked the menu plugin into $SWIFTBAR_PLUGIN_DIR"
else
  echo "SwiftBar: plugin folder not found, skipped the menu. Install SwiftBar and run this script again."
fi

# Hammerspoon blocks AppleScript and its CLI by default, so a restart is how the new config loads.
osascript -e 'tell application "Hammerspoon" to quit' >/dev/null 2>&1 || true
sleep 2
open -a Hammerspoon

if ! command -v nightlight >/dev/null 2>&1; then
  echo "Warning: nightlight is not on PATH. init.lua expects it at /opt/homebrew/bin/nightlight." >&2
fi

cat <<'EOF'

Done. One step macOS does not allow a script to do:
  System Settings -> Privacy & Security -> Accessibility -> Hammerspoon -> on
Shortcuts:
  Ctrl+Option+Space        keyboard backlight  (off, 33, 66, 100)
  Ctrl+Option+Shift+Space  Night Shift warmth  (off, 33, 66, 100)
Turn them off or change them from the ⌨️ menu in SwiftBar.
EOF
