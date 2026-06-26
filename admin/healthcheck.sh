#!/usr/bin/env bash
#
# healthcheck.sh — check a GitLab instance's readiness/liveness endpoints.
#
#   healthcheck.sh [--url https://gitlab.example.com]
#
set -uo pipefail

URL="${1:-https://gitlab.example.com}"
[[ "$URL" == --url ]] && URL="$2"

check() {
    local path="$1" code
    code=$(curl -sk -o /dev/null -w '%{http_code}' "${URL}${path}")
    if [[ "$code" == "200" ]]; then
        echo "  OK   ${path} (200)"
    else
        echo "  FAIL ${path} (${code})"
        return 1
    fi
}

echo "=== GitLab health @ ${URL} ==="
rc=0
check "/-/readiness" || rc=1
check "/-/liveness"  || rc=1
check "/-/health"    || rc=1
echo "=== overall: $( ((rc==0)) && echo HEALTHY || echo DEGRADED ) ==="
exit "$rc"
