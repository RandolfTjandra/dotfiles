#!/bin/sh
# StableBar script widget: WaniKani lesson and review counts.
# The API token is read from 1Password on every run and never written to disk.
# On failure, exit nonzero: StableBar keeps the last counts and shows a warning.

PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

key="$(op read 'op://Personal/Wanikani API key/password')" || exit 1
if [ -z "$key" ]; then
  echo "WaniKani token is empty in 1Password" >&2
  exit 1
fi

# The header goes through stdin so the token doesn't show up in `ps`.
response="$(printf 'Authorization: Bearer %s\n' "$key" |
  curl -fsS --max-time 15 -H @- -H 'Wanikani-Revision: 20170710' \
    https://api.wanikani.com/v2/summary)" || exit 1

printf '%s' "$response" | jq -ce '
  (.data.lessons | map(.subject_ids) | flatten | unique | length) as $lessons
  | (.data.reviews[0].subject_ids // [] | unique | length) as $reviews
  | {text: "wk l:\($lessons) r:\($reviews)",
     tooltip: "WaniKani: \($lessons) lessons, \($reviews) reviews"}'
