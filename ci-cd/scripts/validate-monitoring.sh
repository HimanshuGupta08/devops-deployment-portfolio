#!/usr/bin/env bash

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

export GRAFANA_ADMIN_PASSWORD="${GRAFANA_ADMIN_PASSWORD:-validation-only}"

compose() {
  docker compose \
    -f compose.yaml \
    -f compose.monitoring.yaml "$@"
}

echo "=== Compose configuration ==="

compose config --quiet

get_image() {
  compose config --format json |
    python3 -c '
import json, sys
print(json.load(sys.stdin)["services"][sys.argv[1]]["image"])
' "$1"
}

PROMETHEUS_IMAGE=$(get_image prometheus)
ALERTMANAGER_IMAGE=$(get_image alertmanager)
BLACKBOX_IMAGE=$(get_image blackbox)

echo "=== Prometheus configuration ==="

docker run --rm \
  --network none \
  --entrypoint /bin/promtool \
  -v "$ROOT/monitoring/prometheus:/etc/prometheus:ro" \
  "$PROMETHEUS_IMAGE" \
  check config /etc/prometheus/prometheus.yml

echo "=== Prometheus alert rules ==="

docker run --rm \
  --network none \
  --entrypoint /bin/promtool \
  -v "$ROOT/monitoring/prometheus:/tests:ro" \
  -w /tests \
  "$PROMETHEUS_IMAGE" \
  check rules alerts.yml

echo "=== Alert rule unit tests ==="

docker run --rm \
  --network none \
  --entrypoint /bin/promtool \
  -v "$ROOT/monitoring/prometheus:/tests:ro" \
  -w /tests \
  "$PROMETHEUS_IMAGE" \
  test rules alerts.test.yml blackbox-alerts.test.yml

echo "=== Alertmanager configuration ==="

docker run --rm \
  --network none \
  --entrypoint /bin/amtool \
  -v "$ROOT/monitoring/alertmanager:/tests:ro" \
  "$ALERTMANAGER_IMAGE" \
  check-config /tests/alertmanager.yml

echo "=== Blackbox Exporter configuration ==="

docker run --rm \
  --network none \
  --user 65534:65534 \
  -v "$ROOT/monitoring/blackbox:/tests:ro" \
  "$BLACKBOX_IMAGE" \
  --config.file=/tests/blackbox.yml \
  --config.check

echo "=== Grafana dashboard validation ==="

python3 <<'PY'
import json
from pathlib import Path

directory = Path("monitoring/grafana/dashboards")
files = sorted(directory.glob("*.json"))

expected = {
    "devops-demo-overview",
    "devops-endpoint-monitoring"
}

uids = set()

for path in files:
    dashboard = json.loads(path.read_text())

    uid = dashboard.get("uid")
    title = dashboard.get("title")
    panels = dashboard.get("panels")

    if not uid or not title or not panels:
        raise SystemExit(f"Invalid dashboard: {path}")

    if uid in uids:
        raise SystemExit(f"Duplicate dashboard UID: {uid}")

    uids.add(uid)

    print(f"PASS: {title} ({len(panels)} panels)")

if not expected.issubset(uids):
    raise SystemExit("Required dashboards missing")
PY

echo "=== All monitoring validation checks passed ==="
