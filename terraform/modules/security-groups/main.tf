locals {
  name = "${var.project_name}-${var.environment}"

  tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

# Security Groups

resource "aws_security_group" "alb" {
  name        = "${local.name}-alb-sg"
  description = "Load balancer security group"
  vpc_id      = var.vpc_id

  tags = merge(local.tags, {
    Name = "${local.name}-alb-sg"
  })
}

resource "aws_security_group" "app" {
  name        = "${local.name}-app-sg"
  description = "Application security group"
  vpc_id      = var.vpc_id

  tags = merge(local.tags, {
    Name = "${local.name}-app-sg"
  })
}

resource "aws_security_group" "db" {
  name        = "${local.name}-db-sg"
  description = "Database security group"
  vpc_id      = var.vpc_id

  tags = merge(local.tags, {
    Name = "${local.name}-db-sg"
  })
}

# ALB ingress

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  description = "Allow inbound HTTP from approved CIDRs"
  for_each    = var.allowed_web_cidrs

  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = each.value
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  description = "Allow inbound HTTPS from approved CIDRs"
  for_each    = var.allowed_web_cidrs

  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = each.value
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

# ALB to Application

resource "aws_vpc_security_group_egress_rule" "alb_to_app" {
  description                  = "Allow ALB traffic to application servers"
  security_group_id            = aws_security_group.alb.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = var.app_port
  to_port                      = var.app_port
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "app_from_alb" {
  description                  = "Allow application traffic from ALB only"
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = var.app_port
  to_port                      = var.app_port
  ip_protocol                  = "tcp"
}

# Application to Database

resource "aws_vpc_security_group_egress_rule" "app_to_db" {
  description                  = "Allow application access to PostgreSQL"
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.db.id
  from_port                    = var.db_port
  to_port                      = var.db_port
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "db_from_app" {
  description                  = "Allow PostgreSQL traffic from application servers"
  security_group_id            = aws_security_group.db.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = var.db_port
  to_port                      = var.db_port
  ip_protocol                  = "tcp"
}

# Application outbound HTTPS

resource "aws_vpc_security_group_egress_rule" "app_https" {
  description       = "Allow outbound HTTPS for AWS services"
  security_group_id = aws_security_group.app.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}
