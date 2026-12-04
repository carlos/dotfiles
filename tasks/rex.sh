#!/usr/bin/env bash
# Rex keeps its theme and font in app preferences, not in init.lua.
# Custom themes are a JSON blob stored as data under Workspace.customThemes;
# rex/themes.json is a byte-for-byte copy of it (re-export after editing themes
# in Rex: see README). The selected theme IDs below refer to entries in it.
set -euo pipefail

DOMAIN="com.superlogical.rex"
THEMES_FILE="$(cd "$(dirname "$0")/.." && pwd)/rex/themes.json"

DARK_THEME_ID="custom-915B42A5-9A2A-443A-8291-9955E1DC77C0"  # Catppuccin Frappe
LIGHT_THEME_ID="merino-light"                                # built in
FONT_NAME="OpenMono"                                         # from tasks/fonts.sh
FONT_SIZE="16"

want_hex="$(xxd -p "$THEMES_FILE" | tr -d '\n')"
# plutil can't address keys containing dots, so read the data value with Python.
have_hex="$(defaults export "$DOMAIN" - 2>/dev/null | python3 -I -c '
import io, plistlib, sys
try:
    print(plistlib.load(io.BytesIO(sys.stdin.buffer.read())).get("Workspace.customThemes", b"").hex())
except Exception:
    pass
' || true)"

current() { defaults read "$DOMAIN" "$1" 2>/dev/null || true; }

if [[ $have_hex == "$want_hex" ]] \
  && [[ $(current Workspace.darkThemeID) == "$DARK_THEME_ID" ]] \
  && [[ $(current Workspace.lightThemeID) == "$LIGHT_THEME_ID" ]] \
  && [[ $(current Workspace.terminalFontName) == "$FONT_NAME" ]] \
  && [[ $(current Workspace.terminalFontPointSize) == "$FONT_SIZE" ]] \
  && [[ $(current Workspace.terminalUseThemePalette) == "0" ]]; then
  echo "Rex theme and font already configured."
  exit 0
fi

# A running Rex would overwrite these with its in-memory values.
if pgrep -xq Rex; then
  echo "Rex theme/font settings differ from the repo, but Rex is running."
  echo "Quit Rex and re-run: mise run rex"
  exit 0
fi

echo "Applying Rex theme and font settings..."
defaults write "$DOMAIN" Workspace.customThemes -data "$want_hex"
defaults write "$DOMAIN" Workspace.darkThemeID -string "$DARK_THEME_ID"
defaults write "$DOMAIN" Workspace.lightThemeID -string "$LIGHT_THEME_ID"
defaults write "$DOMAIN" Workspace.terminalFontName -string "$FONT_NAME"
defaults write "$DOMAIN" Workspace.terminalFontPointSize -float "$FONT_SIZE"
defaults write "$DOMAIN" Workspace.terminalUseThemePalette -bool false
