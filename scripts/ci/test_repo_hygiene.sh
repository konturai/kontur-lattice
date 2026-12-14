#!/usr/bin/env bash
# Generic repository hygiene checks. No organisation-specific names are listed here.
# Restricted names are checked before publishing by a separate private check that lives outside this repository.
set -euo pipefail
SELF=':!scripts/ci/test_repo_hygiene.sh'
fail=0

check_absent() { # description, regex
  local hits
  hits="$(git grep -I -n -E -e "$2" -- . "$SELF" || true)"
  if [ -n "$hits" ]; then
    echo "hygiene: $1" >&2
    printf '%s\n' "$hits" | cut -d: -f1,2 | sort -u >&2
    fail=1
  fi
}

# Secret-like assignments with a long literal value.
check_absent "possible hard-coded secret" "(password|passwd|secret|token|api[_-]?key)[\"']?[[:space:]]*[:=][[:space:]]*[\"'][A-Za-z0-9_/+-]{20,}"
# Secret-like URL credentials.
check_absent "credentials embedded in a URL" "[a-z]+://[^/[:space:]:]+:[^/[:space:]@]+@"
# Private IP address literals (localhost 127.x is allowed).
check_absent "private IP address literal" "\b(10\.[0-9]{1,3}|192\.168|172\.(1[6-9]|2[0-9]|3[01]))\.[0-9]{1,3}\.[0-9]{1,3}\b"
# Internal-style host names: the name must end with an internal-only suffix.
check_absent "internal-style host name" "\b[a-z0-9-]+\.(internal|intranet|corp|lan)([^a-z0-9.-]|$)"
# Object-storage literals that are not variables, placeholders, or documented public third-party data buckets.
s3_hits="$(git grep -I -n -o -E -e 's3://[^[:space:]"'"'"'/]+' -- . "$SELF" \
  | grep -v -E 's3://(\$|\{|YOUR_|your-|[)?(]|dataforgood-fb-data$|fsq-os-places-us-east-1$)' || true)"
if [ -n "$s3_hits" ]; then
  echo "hygiene: hard-coded s3:// bucket" >&2
  printf '%s\n' "$s3_hits" | cut -d: -f1,2 | sort -u >&2
  fail=1
fi
# Workflows must not use secrets.
if [ -e .github/workflows ] && git grep -n -E 'secrets\.' -- .github >/dev/null; then
  echo "hygiene: workflows must not use secrets" >&2
  fail=1
fi
# IDE project settings must not be tracked.
if git ls-files '.idea' '.vscode' | grep -q .; then
  echo "hygiene: IDE project settings are tracked" >&2
  fail=1
fi

[ "$fail" -eq 0 ] && echo "hygiene ok"
exit "$fail"
