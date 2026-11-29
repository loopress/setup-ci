#!/usr/bin/env bash
# Tests for resolve-wp-image.sh: inputs, runtime in loopress.json, none.
set -uo pipefail

SCRIPT="$(cd "$(dirname "$0")" && pwd)/resolve-wp-image.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
FAILED=0

# run <name> <want> <loopress.json content or ""> <wp input> <php input>
run() {
  local name="$1" want="$2" json="$3" wp="$4" php="$5" got
  rm -f "$TMP/loopress.json"
  [ -z "$json" ] || printf '%s' "$json" >"$TMP/loopress.json"
  got="$(LOOPRESS_PROJECT_FILE="$TMP/loopress.json" LOOPRESS_WP_VERSION="$wp" LOOPRESS_PHP_VERSION="$php" bash "$SCRIPT" 2>/dev/null)"
  if [ "$got" = "$want" ]; then echo "ok   $name"; else echo "FAIL $name: want '$want', got '$got'"; FAILED=1; fi
}

RT='{"runtime":{"wordpress":"6.6","php":"8.1"}}'
run "no file, no inputs" "latest" "" "" ""
run "file without runtime" "latest" '{"a":1}' "" ""
run "runtime" "6.6-php8.1" "$RT" "" ""
run "inputs win" "6.5-php8.3" "$RT" "6.5" "8.3"
run "wp input only keeps runtime php" "6.5-php8.1" "$RT" "6.5" ""
run "php input only keeps runtime wp" "6.6-php8.3" "$RT" "" "8.3"
run "wp latest input" "php8.1" "$RT" "latest" ""
run "inputs without file" "6.5-php8.2" "" "6.5" "8.2"
run "php only" "php8.2" "" "" "8.2"
run "wp only" "6.5" "" "6.5" ""

if LOOPRESS_PROJECT_FILE=/nonexistent LOOPRESS_WP_VERSION='6.6; rm' bash "$SCRIPT" >/dev/null 2>&1; then
  echo "FAIL invalid version accepted"; FAILED=1
else
  echo "ok   invalid version rejected"
fi

exit "$FAILED"
