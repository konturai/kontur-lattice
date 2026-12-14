#!/usr/bin/env bash
# Parses the Makefile with stub include files and fails on syntax errors only.
set -euo pipefail
work="$(mktemp -d)"
trap 'rm -r "$work"' EXIT
cp Makefile "$work/Makefile"
: > "$work/runner_make"
: > "$work/osm_make"
printf 'PGDATABASE=test\nSLACK_CHANNEL=x\nSLACK_BOT_NAME=x\nSLACK_BOT_EMOJI=x\nSLACK_KEY=x\nHDX_API_TOKEN=x\n' > "$work/config.inc.sh"
cd "$work"
out="$(GEOCINT_WORK_DIRECTORY="$work" make -n -p all 2>&1 >/dev/null || true)"
if printf '%s\n' "$out" | grep -E 'missing separator|unterminated|recipe commences|invalid syntax|Extraneous text'; then
  echo "Makefile syntax error" >&2
  exit 1
fi
echo "Makefile parses"
