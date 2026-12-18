# DevOps Infrastructure \& Automation Portfolio

## About Me

!\[Terraform CI](https://github.com/HimanshuGupta08/devops-deployment-portfolio/actions/workflows/terraform-ci.yml/badge.svg)

I am a DevOps Engineer specializing in AWS cloud infrastructure, Infrastructure as Code, CI/CD automation, application deployment, security, and observability.

My focus is on building scalable, secure, cost-efficient infrastructure and reducing manual operational overhead through automation.

## Services

### AWS Infrastructure \& Application Deployment

* AWS EC2, VPC, IAM and Security Groups
* Application Load Balancer and Auto Scaling
* Nginx reverse proxy and SSL configuration
* Docker and PM2 application deployment
* PostgreSQL and Amazon RDS
* Infrastructure provisioning using Terraform

### CI/CD Pipeline Automation

* GitHub Actions, Jenkins and Azure DevOps
* Automated build, test and deployment
* Secure AWS authentication using OIDC
* Deployment health checks
* Rollback strategies
* Environment-specific deployment configurations

### Infrastructure Monitoring

* Prometheus and Grafana
* Centralized logging using Loki
* Slack alerting
* AWS CloudWatch
* Infrastructure health monitoring

## Technology Stack

|Category|Technologies|
|-|-|
|Cloud|AWS, Azure|
|IaC|Terraform|
|CI/CD|GitHub Actions, Jenkins, Azure DevOps|
|Containers|Docker, Docker Compose|
|Monitoring|Prometheus, Grafana, Loki|
|Web Servers|Nginx, Apache|
|Databases|PostgreSQL, MySQL|
|Security|IAM, OIDC, SSL/TLS, Cloudflare|
|Operating System|Linux, Ubuntu|

## Portfolio Projects

|Project|Description|Status|
|-|-|-|
|AWS Infrastructure Architecture|Scalable cloud architecture reference|Planned|
|Terraform Infrastructure|Reusable AWS provisioning templates|Planned|
|CI/CD Automation|Automated application deployment|Planned|
|Infrastructure Monitoring|Centralized metrics and logging|Planned|
|Backup and Disaster Recovery|PostgreSQL backup and recovery examples|Planned|

## Engineering Principles

* Infrastructure as Code
* Least-privilege access
* Automated deployments
* High availability
* Cost optimization
* Centralized observability
* Disaster recovery readiness

## Disclaimer

This repository contains independently developed reference architectures and demonstration configurations. It does not contain proprietary source code, production credentials, customer data, or confidential employer infrastructure.


## Infrastructure Security

The AWS reference architecture implements reusable security,
encryption, monitoring and logging controls.

| Metric | Result |
|---|---:|
| Terraform modules | 11 |
| Resources scanned | 71 |
| Passed security checks | 211 |
| Outstanding findings | 22 |
| Checkov pass rate | 90.56% |

Detailed assessment:
[Security Assessment](security/aws-security-assessment.md)

This infrastructure is statically validated and has not been
provisioned in AWS. Production readiness requires further
testing and security review.

## Containerized Application Demonstration

A standalone Node.js API demonstrating containerized deployment
and automated CI/CD practices.

### Application Features

- Lightweight Node.js API
- Seven automated application tests
- Liveness and readiness endpoints
- Prometheus-compatible metrics
- Graceful shutdown

### Container Security

- Multi-stage Docker build
- Non-root container execution
- Read-only root filesystem
- Linux capability restrictions
- Resource limits
- Isolated backend network
- Nginx reverse proxy
- Restricted external metrics access
- Container log rotation

### Local Deployment

Run from the repository root in a Linux Docker environment:

    docker compose up -d --build --wait

Application URL: http://localhost:8080

### Integration Testing

    bash ci-cd/scripts/smoke-test.sh

### Stop Deployment

    docker compose down

### Application CI/CD

The GitHub Actions workflow performs application testing,
Docker image builds, Trivy vulnerability scanning,
temporary integration deployment and automated smoke tests.

Container vulnerability findings are initially advisory.
No permanent cloud deployment is performed.

## DevSecOps Case Study

Container security remediation achieved:

| Metric | Improvement |
|---|---|
| HIGH and CRITICAL findings | 56 to 0 |
| Application image disk usage | 331 MB to 215 MB |
| Image disk usage reduction | 35.05% |
| Application tests | 7/7 passed |
| Vulnerability suppression | None |

Trivy security scanning is configured to block integration
deployment when HIGH or CRITICAL findings are detected.

Detailed assessment:
[Container Security Hardening](case-studies/container-security-hardening.md)

Results reflect the security assessment performed on
December 17, 2026.

## Application and endpoint monitoring

This local Docker Compose demo checks the API from two perspectives. Prometheus reads the Node.js process metrics directly. Blackbox Exporter sends HTTP requests through NGINX, so a working metrics endpoint alone cannot make the proxy look healthy.

[Setup and architecture](monitoring/README.md) · [Security case study](case-studies/observability-hardening.md) · [Troubleshooting runbook](runbooks/monitoring-troubleshooting.md)

![Endpoint dashboard showing five healthy endpoints and a historical gap in observations](documentation/screenshots/endpoint-monitoring.webp)

The timeline keeps missing observations visible. The blank interval cannot establish whether the application was available.

<details>
<summary>Application dashboard</summary>

![Application scrape status, uptime, request count and process memory](documentation/screenshots/application-overview.webp)

</details>
