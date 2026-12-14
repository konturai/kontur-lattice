#!/usr/bin/env bash
# The default build must refuse GADM input unless GADM_ALLOW=1.
set -euo pipefail
work="$(mktemp -d)"
trap 'rm -r "$work"' EXIT
cp Makefile "$work/Makefile"
: > "$work/runner_make"
: > "$work/osm_make"
printf 'PGDATABASE=test\n' > "$work/config.inc.sh"
cd "$work"
mkdir -p data/in/gadm
rc=0
out="$(GEOCINT_WORK_DIRECTORY="$work" make data/in/gadm/gadm_410-levels.zip 2>&1)" || rc=$?
if [ "$rc" -eq 0 ] || ! printf '%s\n' "$out" | grep -q 'excluded from the public release'; then
  echo "GADM gate did not stop the build as expected" >&2
  exit 1
fi
echo "GADM gate ok"
