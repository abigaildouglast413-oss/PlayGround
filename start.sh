#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DIST_DIR="$PROJECT_DIR/dist"
PORT="${PORT:-3000}"
DEPLOYMENT_FILE="/home/runner/work/_temp/omgithub-web/deployment-output.json"

run() { /usr/bin/time -p "$@"; }

[[ "$PORT" =~ ^[0-9]+$ ]] || { echo "PORT must be numeric: $PORT" >&2; exit 1; }
run test -f "$PROJECT_DIR/src/index.html"
run mkdir -p "$DIST_DIR" "$(dirname "$DEPLOYMENT_FILE")"
# This is a static project with no local package dependencies to install.
run cp "$PROJECT_DIR/src/index.html" "$DIST_DIR/index.html"
run node -e 'const fs=require("node:fs"); const [project,directory,file]=process.argv.slice(1); fs.writeFileSync(file, JSON.stringify({project,directory}, null, 2)+"\n")' "$PROJECT_DIR" "$DIST_DIR" "$DEPLOYMENT_FILE"

# Keep the server in the foreground so the controller-owned tmux session supervises it.
run bash -c 'cd "$1" && exec python3 -m http.server "$2" --bind 0.0.0.0' _ "$DIST_DIR" "$PORT"
