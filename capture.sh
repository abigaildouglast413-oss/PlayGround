#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the web runtime scripts}"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR for screenshot evidence}"

run() { /usr/bin/time -p "$@"; }
run mkdir -p "$CAPTURE_DIR"
CAPTURE_DIR_REAL="$(run realpath "$CAPTURE_DIR")"
case "$CAPTURE_DIR_REAL/" in
  "$PROJECT_DIR/"*) echo "Capture evidence must be outside the project: $CAPTURE_DIR_REAL" >&2; exit 1 ;;
esac
run test -f "$RUNTIME_DIR/scripts/default-capture.mjs"
# The runtime capture opens CAPTURE_URL in Chromium, waits for a visible canvas,
# captures 1440x900 desktop and 390x844 mobile, then closes its own browser.
run env CAPTURE_URL="$CAPTURE_URL" CAPTURE_DIR="$CAPTURE_DIR_REAL" \
  CAPTURE_READY_SELECTOR="canvas" CAPTURE_STRICT=1 CAPTURE_AUTO_START=false \
  node "$RUNTIME_DIR/scripts/default-capture.mjs"
