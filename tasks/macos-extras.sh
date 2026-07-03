#!/usr/bin/env bash
# macOS defaults that can't be expressed in [bootstrap.macos.defaults]:
# -currentHost writes, -dict-add entries, and values needing $HOME expansion.
set -euo pipefail

echo "Applying non-declarative macOS defaults..."

# Save screenshots to the Downloads folder ($HOME expansion)
defaults write com.apple.screencapture location -string "${HOME}/Downloads"

# Prevent Photos from opening automatically when devices are plugged in (-currentHost)
defaults -currentHost write com.apple.ImageCapture disableHotPlug -bool true

# Messages: disable smart quotes and continuous spell checking (-dict-add)
defaults write com.apple.messageshelper.MessageController SOInputLineSettings -dict-add "automaticQuoteSubstitutionEnabled" -bool false
defaults write com.apple.messageshelper.MessageController SOInputLineSettings -dict-add "continuousSpellCheckingEnabled" -bool false

# Refresh affected apps so changes are visible without a logout
killall Dock &>/dev/null || true
killall Finder &>/dev/null || true

echo "Done."
