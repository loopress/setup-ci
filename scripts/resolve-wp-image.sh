#!/usr/bin/env bash
# Prints the tag of the official `wordpress` image to boot.
#
# Each of WordPress and PHP comes, in order, from: the explicit input (LOOPRESS_WP_VERSION,
# LOOPRESS_PHP_VERSION), then `runtime` in loopress.json (written by `lps pull` of a production
# environment), then nothing (latest WordPress, the image's own PHP).
#
# LOOPRESS_PROJECT_FILE: path to loopress.json (default: ./loopress.json). A missing file or no
# `runtime` key is fine.
set -euo pipefail

FILE="${LOOPRESS_PROJECT_FILE:-loopress.json}"
wp="${LOOPRESS_WP_VERSION:-}"
php="${LOOPRESS_PHP_VERSION:-}"

if [ -f "$FILE" ] && { [ -z "$wp" ] || [ -z "$php" ]; }; then
  if ! command -v jq >/dev/null 2>&1; then
    echo "jq is required to read runtime from $FILE" >&2
    exit 1
  fi
  [ -n "$wp" ] || wp="$(jq -r '.runtime.wordpress // empty' "$FILE")"
  [ -n "$php" ] || php="$(jq -r '.runtime.php // empty' "$FILE")"
fi

[ "$wp" != "latest" ] || wp=""

valid() { [[ "$1" =~ ^[0-9]+(\.[0-9]+){0,2}$ ]]; }
for v in "$wp" "$php"; do
  if [ -n "$v" ] && ! valid "$v"; then
    echo "Invalid version \"$v\": expected something like 6.6 or 8.1" >&2
    exit 1
  fi
done

if [ -n "$wp" ] && [ -n "$php" ]; then
  echo "${wp}-php${php}"
elif [ -n "$php" ]; then
  echo "php${php}"
elif [ -n "$wp" ]; then
  echo "$wp"
else
  echo "latest"
fi
