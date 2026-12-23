#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL to capture.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory.}"
: "${RUNTIME_DIR:?RUNTIME_DIR must point to the installed OMGithub runtime.}"

capture_dir_abs="$(/usr/bin/time -p realpath -m "$CAPTURE_DIR")"
project_dir_abs="$(/usr/bin/time -p realpath -m "$PROJECT_DIR")"
case "$capture_dir_abs/" in
  "$project_dir_abs/"*) echo "CAPTURE_DIR must be outside PROJECT_DIR." >&2; exit 1 ;;
esac

/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
export CAPTURE_URL CAPTURE_DIR
set +e
/usr/bin/time -p node "${RUNTIME_DIR}/scripts/default-capture.mjs"
status=$?
set -e
exit "$status"
