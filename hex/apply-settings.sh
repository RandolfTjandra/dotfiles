#!/bin/sh
# Apply the Hex preferences tracked here. Run by hand on a new Mac, with Hex open:
#   ./hex/apply-settings.sh
# settings.json lists only choices that differ from Hex's defaults. Hex's own
# settings file isn't linked because the app rewrites it. Changes made in Hex's
# window don't come back here, so update these files by hand.

set -e
here="$(cd "$(dirname "$0")" && pwd)"

if ! command -v hex >/dev/null 2>&1; then
  echo "hex isn't on your PATH. Install Hex and open it once." >&2
  exit 1
fi
# Vocabulary goes through the running app.
if ! hex status >/dev/null 2>&1; then
  echo "Hex isn't running. Run 'hex start', then try again." >&2
  exit 1
fi

hex settings apply "$here/settings.json"

# Adding a term that's already there changes nothing.
hex vocabulary add codex --sounds-like "codecs"
hex vocabulary add Alucard
hex vocabulary add dotfiles --sounds-like ".files"
hex vocabulary add Herdr --sounds-like "herder"
hex vocabulary add Ghostty --sounds-like "ghosty"

echo "Hex settings applied."
echo "Keyboard switching needs these speech models (large downloads):"
echo "  hex model install cohere_transcribe_2   # Japanese"
echo "  hex model install parakeet_unified_en   # English; install last, it becomes the current model"
