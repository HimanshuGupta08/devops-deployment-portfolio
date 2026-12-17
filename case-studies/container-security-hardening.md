# Container Security and CI/CD Hardening

## Objective

Implement a secure containerized application deployment
with automated testing, vulnerability scanning and
CI/CD security enforcement.

## Initial Assessment

The initial Trivy assessment identified:

| Container | HIGH | CRITICAL | Total |
|---|---:|---:|---:|
| Node.js application | 49 | 1 | 50 |
| Nginx reverse proxy | 6 | 0 | 6 |
| Total | 55 | 1 | 56 |

## Root Cause

- Unnecessary operating system packages in the Node.js image.
- Vulnerable npm-bundled dependencies.
- Outdated BusyBox packages in the Nginx base image.

## Remediation

### Application Container

- Implemented multi-stage Docker builds.
- Migrated to Distroless Node.js 24 on Debian 13.
- Removed runtime package managers and shell.
- Configured non-root UID and GID 65532.
- Preserved automated tests and container health checks.

### Nginx Container

- Created a customized unprivileged Nginx image.
- Applied Alpine package upgrades during image construction.
- Upgraded BusyBox-related packages to 1.37.0-r34.
- Preserved non-root UID 101.

## Security Assessment Results

Assessment date: 2026-12-17

| Metric | Before | After |
|---|---:|---:|
| HIGH findings | 55 | 0 |
| CRITICAL findings | 1 | 0 |
| Reported findings | 56 | 0 |
| Application image disk usage | 331 MB | 215 MB |
| Application image content size | 81.3 MB | 55.7 MB |
| Automated application tests | 7/7 | 7/7 |

## Measurable Improvements

- 100% reduction in reported HIGH and CRITICAL findings.
- 35.05% reduction in application image disk usage.
- 31.49% reduction in application image content size.
- No vulnerability suppressions.

## CI/CD Security Gate

Trivy is configured to fail the workflow when HIGH or
CRITICAL vulnerabilities are detected.

Unfixed vulnerabilities remain included in the assessment.

## Runtime Security Controls

- Non-root containers.
- Read-only container filesystems.
- Dropped Linux capabilities.
- Disabled privilege escalation.
- CPU, memory and process limits.
- Isolated application network.
- Restricted external metrics access.
- Health checks and container log rotation.

## Limitations

Results reflect the scanner database and severity filters
at the time of assessment.

Zero reported findings do not guarantee vulnerability-free
software.

Immutable image and GitHub Actions pinning remain pending.
Scanner version updates and OS lifecycle detection require
further review.

This implementation was validated locally and in a temporary
GitHub Actions integration environment.

No AWS resources were provisioned.
