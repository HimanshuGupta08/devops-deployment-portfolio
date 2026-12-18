# Monitoring incident runbook

Run from the repository root in WSL. Record the affected time range and preserve logs before changing anything. Keep database copies, credentials and raw logs outside Git.

## First checks

```bash
sudo docker ps -a --filter label=com.docker.compose.project=devops-portfolio
curl -fsS http://127.0.0.1:9090/-/ready
curl -fsS http://127.0.0.1:3001/api/health
curl -fsS http://127.0.0.1:9093/-/ready
curl -fsS http://127.0.0.1:9090/api/v1/alertmanagers
bash ci-cd/scripts/smoke-test.sh
```

## Identify the failing layer

Use the [Prometheus query page](http://127.0.0.1:9090/query) to compare the same instance and time range.

| Signal | Next check |
|---|---|
| `up{job="devops-demo-api"} == 0` | Inspect the app target error and backend network. HTTP 403 on the NGINX metrics route is expected. |
| `up{job="blackbox-http"} == 0` | Check exporter logs and the scrape target. Endpoint health is unknown. |
| Scrape succeeds but `probe_success{job="blackbox-http"} == 0` | Inspect the HTTP code and run the direct probe below. Compare NGINX health with application health. |
| Probes succeed but duration exceeds one second | Compare proxy and API latency. The latency rule requires two minutes of sustained slowness. |
| All series disappear together | Check Prometheus uptime, host sleep, WSL availability and scrape history. Leave the interval unclassified until evidence establishes its cause. |

```bash
curl -fsSG --max-time 10 http://127.0.0.1:9115/probe \
  --data-urlencode 'module=http_200' \
  --data-urlencode 'target=http://nginx:8080/health' |
  grep -E '^probe_(success|http_status_code|duration_seconds) '
```

## Prometheus stopped or rules missing

```bash
sudo docker logs --tail 60 devops-portfolio-prometheus-1
sudo bash ci-cd/scripts/validate-monitoring.sh
```

If the container is stopped, resolve the logged cause and start the existing container with `sudo docker start devops-portfolio-prometheus-1`. For a running container after an intentional rule change, validate the mounted configuration before reloading.

```bash
sudo docker exec devops-portfolio-prometheus-1 promtool check config /etc/prometheus/prometheus.yml &&
  sudo docker kill --signal=SIGHUP devops-portfolio-prometheus-1
```

Confirm `prometheus_config_last_reload_successful` equals 1 and inspect the [loaded rules](http://127.0.0.1:9090/alerts). Check active alerts in both Prometheus and Alertmanager. If Prometheus itself stops, its own rules cannot send an outage notification.

## Grafana panels empty

Check the dashboard time range, Prometheus datasource UID `prometheus` and provisioning logs. Validate JSON with the repository script. Allow 30 seconds for provisioning and refresh. Keep the existing Grafana volume. Avoid deleting volumes to troubleshoot an empty panel.

## Recovery criteria

Verify five successful probes, application scrape status UP, eight loaded rules and both dashboards receiving fresh samples. Review any remaining alerts individually. Record the timeline, cause, corrective action and supporting evidence.
