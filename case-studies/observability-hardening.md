# Hardening a local monitoring stack

**18 December 2026 · Docker Compose on WSL 2**

The initial audit found that Blackbox Exporter ran as root, three services had writable root filesystems and four services followed mutable image tags. The objective was to reduce privileges while keeping five HTTP probes and both Grafana dashboards functional.

## Changes and evidence

| Change | Verification |
|---|---|
| Tested Blackbox as UID/GID 65534 in a temporary container before rollout | All five paths returned HTTP 200 and probe success 1 |
| Pinned Prometheus, Alertmanager and Blackbox by digest | Compose resolved all three pinned references |
| Built Grafana from a pinned base, upgraded Alpine packages and returned to UID 472 | The database health check passed and both dashboards rendered |
| Made all four root filesystems read-only, dropped all capabilities and enabled no-new-privileges | Runtime inspection confirmed all four controls including non-root users |
| Restricted published ports to loopback and set CPU, memory and PID limits | Checked host bindings and limits in Docker |
| Backed up Grafana before rollout | The offline SQLite copy passed its integrity check. A restore drill remains outstanding |

## Vulnerability scan

Trivy reported the following HIGH findings. Each package or binary occurrence counts separately, so the same CVE may appear multiple times. Both Grafana scans reported zero CRITICAL findings. The other three baseline scans also reported zero CRITICAL findings.

| Image | Baseline HIGH | After Grafana update |
|---|---:|---:|
| Grafana | 143 | 130 |
| Prometheus | 16 | 16 |
| Alertmanager | 18 | 18 |
| Blackbox Exporter | 8 | 8 |
| **Total** | **185** | **172** |

Only Grafana was rescanned for this comparison. The other counts carry forward from the baseline. The 13 fewer findings match the original Alpine package count. Updating Alpine alone cannot remediate dependencies compiled into Go binaries. The baseline included Go standard library, x/net and bundled Tempo findings.

## Remaining work

The repository maintainer should review HIGH findings on each image update, track affected components and fixed versions, refresh digests and rescan. The Grafana build uses live Alpine repositories, so rebuilding the same Dockerfile can produce different package versions. Record the resulting image identity alongside each scan.

Monitoring CI reports HIGH and CRITICAL findings and blocks on CRITICAL findings or scanner errors. HIGH findings remain open even when the workflow passes. Review the scan logs before merging. Runtime restrictions reduce exposure but do not resolve vulnerable dependencies.
