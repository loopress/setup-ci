#!/usr/bin/env bash
set -euo pipefail

COMPOSE_FILE="${LOOPRESS_COMPOSE_FILE:-/tmp/loopress-compose.yml}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# GitLab downloads the resolver as /tmp/loopress-resolve.sh, this script as /tmp/loopress-start.sh.
RESOLVER="$HERE/resolve-wp-image.sh"
[ -f "$RESOLVER" ] || RESOLVER="/tmp/loopress-resolve.sh"

LOOPRESS_WP_TAG="$(bash "$RESOLVER")"
export LOOPRESS_WP_TAG
echo "WordPress image: wordpress:$LOOPRESS_WP_TAG"

if ! docker pull --quiet "wordpress:$LOOPRESS_WP_TAG" >/dev/null; then
  echo "The image wordpress:$LOOPRESS_WP_TAG could not be pulled: that WordPress and PHP pair may not exist as an official tag. Set the wp-version and php-version inputs (LOOPRESS_WP_VERSION and LOOPRESS_PHP_VERSION on GitLab), or fix \"runtime\" in loopress.json." >&2
  exit 1
fi

docker compose -f "$COMPOSE_FILE" up -d --wait --wait-timeout 180
echo "WordPress is ready"
