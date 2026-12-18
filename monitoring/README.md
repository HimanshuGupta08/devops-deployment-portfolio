# Local monitoring stack

The stack answers two questions. Can Prometheus read the application metrics? Can an HTTP client reach the application through NGINX?

```mermaid
flowchart TD
  G[Grafana] -->|Queries| P[Prometheus]
  P -->|Scrapes /metrics| A[Node.js API]
  P -->|Requests probes| B[Blackbox Exporter]
  B -->|HTTP| N[NGINX]
  N -->|Proxies application routes| A
  P -->|Forwards alerts| M[Alertmanager]
```

Blackbox runs inside the Compose network. These probes do not measure public DNS, TLS or internet reachability. NGINX serves `/nginx-health` itself and denies public access to `/metrics`. Prometheus scrapes `app:3000/metrics` on the backend network.

## Start a fresh local deployment

Use Bash with Docker Engine, Compose, Python 3 and curl. Run from the repository root. On WSL with sudo, enter a dedicated Grafana password when prompted. Keep it out of Git and avoid sharing rendered Compose output.

```bash
read -rsp "Grafana admin password: " GRAFANA_ADMIN_PASSWORD
echo
export GRAFANA_ADMIN_PASSWORD

portfolio_compose() {
  sudo --preserve-env=GRAFANA_ADMIN_PASSWORD docker compose \
    -f compose.yaml -f compose.monitoring.yaml "$@"
}

test -n "$GRAFANA_ADMIN_PASSWORD" &&
  portfolio_compose config --quiet &&
  portfolio_compose build app nginx grafana &&
  portfolio_compose up -d --no-build &&
  portfolio_compose ps
```

Grafana uses a locally built image. Its initial admin password applies to a fresh database. Keep the named data volumes when restarting services. Prometheus retains up to seven days of data subject to the configured 1 GB size limit.

| Local interface | Purpose |
|---|---|
| [NGINX](http://127.0.0.1:8080/health) | Check the proxied API |
| [Grafana](http://127.0.0.1:3001) | Sign in as admin and open DevOps Portfolio |
| [Prometheus](http://127.0.0.1:9090/targets) | Inspect scrape errors and last scrape times |
| [Alertmanager](http://127.0.0.1:9093) | Inspect active alerts and routing |
| [Blackbox Exporter](http://127.0.0.1:9115) | Inspect the probe service |

## Verify the deployment

Allow time for startup and two scrape intervals. Run these checks from the repository root.

```bash
sudo bash ci-cd/scripts/validate-monitoring.sh
bash ci-cd/scripts/smoke-test.sh
curl -fsS http://127.0.0.1:3001/api/health
curl -fsS http://127.0.0.1:9093/-/ready
curl -fsSG http://127.0.0.1:9090/api/v1/query \
  --data-urlencode 'query=probe_success{job="blackbox-http"}' |
  python3 -m json.tool
```

Expect five values of 1 for `/`, `/health`, `/ready`, `/api/info` and `/nginx-health`. A successful scrape only confirms that the exporter responded. Check the probe result separately.

## Dashboards and alerting

Edit the [dashboard JSON](grafana/dashboards/) in Git. Grafana checks the provisioned directory every 30 seconds. The application dashboard has six panels and the endpoint dashboard has ten. The timeline groups samples by job, environment and instance to keep state changes on one row per endpoint.

The [eight alert rules](prometheus/alerts.yml) cover application availability, missing metrics, memory, restarts, Prometheus self-scraping, failed probes, slow probes and exporter scrape failures. A synthetic warning reached the Alertmanager receiver named `warning-alerts`. External message delivery remains unverified.

The [CI workflow](../.github/workflows/monitoring-ci.yml) validates configuration and tests, then scans four images. See the [security review](../case-studies/observability-hardening.md) and [incident runbook](../runbooks/monitoring-troubleshooting.md).
