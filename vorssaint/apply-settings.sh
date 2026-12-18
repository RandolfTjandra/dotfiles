#!/bin/sh
# Apply Vorssaint's window layout settings. Run by hand on a new Mac after
# opening Vorssaint once:
#   ./vorssaint/apply-settings.sh
# Its preferences file isn't linked because the app rewrites it and mixes in
# machine state. Changes made in the app don't come back here.

set -e
domain="com.vorssaint.utils"

if ! defaults read "$domain" >/dev/null 2>&1; then
  echo "No Vorssaint preferences found. Install Vorssaint and open it once." >&2
  exit 1
fi

# StableBar is 40 points tall and macOS doesn't reserve space for it, so halves
# need at least that much. 42 also matches the top of a 4% margin maximize on a
# 1050-point-tall screen. The app's menu has no 42, so it shows up blank there.
defaults write "$domain" windowLayoutScreenGap -int 42
defaults write "$domain" windowLayoutWindowGap -int 8
defaults write "$domain" windowLayoutMarginPercent -float 4

# Shortcuts are "modifiers:key code", not the key's character. Control+Option+
# Shift is Caps Lock through Karabiner.
hyper="control+option+shift"
defaults write "$domain" windowLayoutShortcutsEnabled -bool true
defaults write "$domain" windowLayoutShortcutLeft -string "$hyper:4"              # H
defaults write "$domain" windowLayoutShortcutRight -string "$hyper:37"            # L
defaults write "$domain" windowLayoutShortcutMarginMaximize -string "$hyper:3"    # F
defaults write "$domain" windowLayoutShortcutCenter -string "$hyper:8"            # C
defaults write "$domain" windowLayoutShortcutPreviousDisplay -string "$hyper:123" # Left arrow
defaults write "$domain" windowLayoutShortcutNextDisplay -string "$hyper:124"     # Right arrow
defaults write "$domain" windowLayoutShortcutTop -string none
defaults write "$domain" windowLayoutShortcutBottom -string none

echo "Vorssaint settings applied. Quit and reopen Vorssaint to load the shortcuts."
