#!/usr/bin/env bash

set -euo pipefail

BASE_URL="${BASE_URL:-http://127.0.0.1:8080}"

check_endpoint() {
    local endpoint="$1"
    local expected="$2"
    local actual

    actual=$(curl --silent --show-error \
        --connect-timeout 5 \
        --max-time 15 \
        --output /dev/null \
        --write-out '%{http_code}' \
        "${BASE_URL}${endpoint}")

    if [[ "$actual" != "$expected" ]]; then
        echo "FAIL: ${endpoint}"
        echo "Expected: ${expected}, Actual: ${actual}"
        exit 1
    fi

    echo "PASS: ${endpoint} returned ${actual}"
}

echo "=== Application Integration Tests ==="

check_endpoint "/" 200
check_endpoint "/health" 200
check_endpoint "/ready" 200
check_endpoint "/api/info" 200
check_endpoint "/nginx-health" 200
check_endpoint "/metrics" 403
check_endpoint "/unknown" 404

echo "=== Response Validation ==="

curl -fsS "${BASE_URL}/" |
    grep -q '"environment":"production"'

curl -fsS "${BASE_URL}/health" |
    grep -q '"status":"healthy"'

curl -fsS "${BASE_URL}/ready" |
    grep -q '"status":"ready"'

echo "=== Security Header Validation ==="

headers=$(curl -fsS -D - -o /dev/null "${BASE_URL}/")

grep -qi '^X-Content-Type-Options: nosniff' <<< "$headers"
grep -qi '^X-Frame-Options: DENY' <<< "$headers"
grep -qi '^Referrer-Policy: no-referrer' <<< "$headers"

echo "All integration smoke tests passed."
