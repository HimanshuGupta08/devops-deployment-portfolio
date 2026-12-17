\# High-Availability AWS Infrastructure



\## Overview



A reference architecture for deploying scalable, secure, and highly available web applications on AWS.



\## Architecture Diagram



```mermaid

flowchart TD

&#x20;   U\[End Users] --> CF\[Cloudflare DNS and WAF]

&#x20;   CF --> ALB\[AWS Application Load Balancer]



&#x20;   subgraph AWS\["AWS Cloud"]

&#x20;       subgraph VPC\["Virtual Private Cloud"]

&#x20;           ALB --> EC1

&#x20;           ALB --> EC2



&#x20;           subgraph AZ1\["Availability Zone 1"]

&#x20;               EC1\[EC2 Application Server]

&#x20;               EC1 --> NG1\[Nginx]

&#x20;               NG1 --> APP1\[Application]

&#x20;           end



&#x20;           subgraph AZ2\["Availability Zone 2"]

&#x20;               EC2\[EC2 Application Server]

&#x20;               EC2 --> NG2\[Nginx]

&#x20;               NG2 --> APP2\[Application]

&#x20;           end



&#x20;           APP1 --> RDS\[(Amazon RDS PostgreSQL)]

&#x20;           APP2 --> RDS



&#x20;           EC1 -. Metrics and Logs .-> MON\[Monitoring Server]

&#x20;           EC2 -. Metrics and Logs .-> MON

&#x20;       end



&#x20;       S3\[Amazon S3 Artifact Storage]

&#x20;   end



&#x20;   GH\[GitHub Actions] --> OIDC\[AWS IAM OIDC]

&#x20;   OIDC --> S3

&#x20;   OIDC --> SSM\[AWS Systems Manager]

&#x20;   SSM --> EC1

&#x20;   SSM --> EC2



&#x20;   MON --> SLACK\[Slack Alerts]

```



\## Infrastructure Components



| Component | Purpose |

|---|---|

| VPC | Network isolation |

| Public Subnets | Internet-facing load balancer |

| Private Subnets | Application and database workloads |

| Application Load Balancer | Traffic distribution and health checks |

| Auto Scaling Group | Application availability and scaling |

| EC2 | Application hosting |

| Nginx | Reverse proxy |

| Amazon RDS | Managed PostgreSQL database |

| Amazon S3 | Deployment artifact storage |

| AWS Systems Manager | Remote deployment execution |

| IAM OIDC | Secure CI/CD authentication |

| Prometheus | Infrastructure metrics |

| Grafana | Monitoring dashboards |

| Loki | Centralized logging |

| Slack | Operational alerts |



\## Security Design



\- Least-privilege IAM policies.

\- Temporary AWS credentials through OIDC.

\- Private application and database subnets.

\- Restricted security group rules.

\- HTTPS encryption.

\- Systems Manager access instead of public SSH.

\- No credentials stored in source control.



\## Deployment Strategy



1\. Application changes are pushed to GitHub.

2\. GitHub Actions builds and tests the application.

3\. Deployment artifacts are uploaded to Amazon S3.

4\. AWS Systems Manager executes deployment commands.

5\. Application health checks validate the deployment.

6\. Previous application versions support rollback.



\## High Availability



Application instances are distributed across multiple availability zones using an Auto Scaling Group.



The load balancer routes traffic to healthy instances. Amazon RDS Multi-AZ can provide database failover capabilities when configured.



\## Cost Optimization



\- EC2 instance rightsizing.

\- Demand-based application scaling.

\- S3 lifecycle policies.

\- Configurable monitoring retention.

\- Resource tagging.

\- AWS budget alerts.



\## Implementation Status



This document represents a proposed reference architecture. Infrastructure provisioning, deployment automation, security validation, and failure recovery testing are planned as separate portfolio implementations.

