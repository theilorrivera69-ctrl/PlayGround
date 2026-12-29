#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the worker runtime}"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR for capture evidence}"

run() {
  /usr/bin/time -p "$@"
}

run node -e 'const {URL}=require("node:url"); const u=new URL(process.argv[1]); if (!/^https?:$/.test(u.protocol)) process.exit(1)' "$CAPTURE_URL"
if [[ "$CAPTURE_DIR" == "$PROJECT_DIR" || "$CAPTURE_DIR" == "$PROJECT_DIR"/* ]]; then
  run /usr/bin/printf 'CAPTURE_DIR must be outside the project source.\n' >&2
  exit 1
fi
[[ -f "$RUNTIME_DIR/scripts/default-capture.mjs" ]] || { run /usr/bin/printf 'Capture runtime is unavailable.\n' >&2; exit 75; }
run /usr/bin/mkdir -p "$CAPTURE_DIR"
export CAPTURE_STRICT=1
run node "$RUNTIME_DIR/scripts/default-capture.mjs"
