"""Evaluate the demo API Trivy report. Never use for other images."""
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

IMAGE = "devops-demo-api:1.0.0"
CVE = "CVE-2026-146838"
EXPIRY = datetime(2027, 1, 17, tzinfo=timezone.utc)


def require(condition, message):
    if not condition:
        raise ValueError(message)


def evaluate(report, now):
    require(report["SchemaVersion"] == 2 and report["ArtifactType"] == "container_image"
            and report["ArtifactName"] == IMAGE, "Unexpected report or image")
    results = report["Results"]
    require(isinstance(results, list) and any(
        r.get("Class") == "os-pkgs" and r.get("Type") == "debian"
        for r in results), "Missing Debian OS scan")
    blocked = 0
    accepted = 0
    for result in results:
        require(isinstance(result.get("Target"), str) and result["Target"], "Missing target")
        findings = result.get("Vulnerabilities", [])
        require(isinstance(findings, list), "Malformed findings")
        for v in findings:
            fields = ("VulnerabilityID", "PkgName", "InstalledVersion", "Severity")
            require(all(isinstance(v.get(k), str) and v[k] for k in fields), "Incomplete finding")
            severity = v["Severity"]
            require(severity in {"HIGH", "CRITICAL"}, "Unexpected severity filter")
            allowed = (
                result.get("Class") == "os-pkgs" and result.get("Type") == "debian"
                and v["VulnerabilityID"] == CVE and v["PkgName"] == "libc6"
                and v["InstalledVersion"] == "2.41-12+deb13u6"
                and severity == "HIGH" and v.get("Status") == "affected"
                and v.get("FixedVersion", "") == "" and now < EXPIRY
            )
            print("EXCEPTION" if allowed else "BLOCK", result["Target"],
                  *(v[k] for k in fields), "fix", v.get("FixedVersion") or "unlisted")
            if allowed:
                accepted += 1
                print(f"::warning::{CVE} remains open. Exception expires {EXPIRY.isoformat()}")
            else:
                blocked += 1
    print(f"Application findings: {blocked} blocked, {accepted} temporarily accepted")
    return 1 if blocked else 0


if __name__ == "__main__":
    report = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    sys.exit(evaluate(report, datetime.now(timezone.utc)))
