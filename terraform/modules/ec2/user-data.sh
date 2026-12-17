#!/bin/bash
set -euxo pipefail

dnf install -y nginx

cat > /usr/share/nginx/html/index.html <<'HTML'
<!DOCTYPE html>
<html>
<head>
    <title>DevOps Portfolio</title>
</head>
<body>
    <h1>AWS Infrastructure Deployment</h1>
    <p>Provisioned using Terraform.</p>
    <p>EC2, ALB and Auto Scaling demonstration.</p>
</body>
</html>
HTML

echo "OK" > /usr/share/nginx/html/nginx-health

systemctl enable --now nginx
systemctl enable --now amazon-ssm-agent
