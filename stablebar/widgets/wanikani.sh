#!/bin/sh
# StableBar script widget: WaniKani lesson and review counts.
# The API token comes from 1Password and is cached in the login Keychain, so
# 1Password only prompts on the first run or after WaniKani rejects the token.
# On failure, exit nonzero: StableBar keeps the last counts and shows a warning.
# To clear the cache: security delete-generic-password -s stablebar-wanikani

PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
service="stablebar-wanikani"

# Secrets go through stdin so they don't show up in `ps`.
fetch() {
  printf 'Authorization: Bearer %s\n' "$1" |
    curl -sS --max-time 15 -w '\n%{http_code}' -H @- \
      -H 'Wanikani-Revision: 20170710' https://api.wanikani.com/v2/summary
}

status=""
key="$(security find-generic-password -s "$service" -w 2>/dev/null)"
if [ -n "$key" ]; then
  response="$(fetch "$key")" || exit 1
  status="${response##*
}"
fi

if [ -z "$key" ] || [ "$status" = 401 ]; then
  key="$(op read 'op://Private/aqbkdeisvbdww6hpfp3t5ab6wm/credential')" || exit 1
  response="$(fetch "$key")" || exit 1
  status="${response##*
}"
  if [ "$status" = 200 ]; then
    printf 'add-generic-password -U -a wanikani -s %s -w "%s"\n' "$service" "$key" |
      security -i >/dev/null || echo "Could not cache the token in Keychain" >&2
  fi
fi

if [ "$status" != 200 ]; then
  echo "WaniKani returned HTTP $status" >&2
  exit 1
fi

printf '%s' "${response%
*}" | jq -ce '
  (.data.lessons | map(.subject_ids) | flatten | unique | length) as $lessons
  | (.data.reviews[0].subject_ids // [] | unique | length) as $reviews
  | {text: "wk l:\($lessons) r:\($reviews)",
     tooltip: "WaniKani: \($lessons) lessons, \($reviews) reviews",
     fields: {lessons: "l:\($lessons)", reviews: "r:\($reviews)"}}'
