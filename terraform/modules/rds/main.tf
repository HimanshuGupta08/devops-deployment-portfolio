resource "aws_db_subnet_group" "main" {
  name       = "${var.name}-db-subnets"
  subnet_ids = var.subnet_ids

  tags = var.tags
}

resource "aws_db_instance" "main" {
  identifier = "${var.name}-postgres"

  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage     = var.allocated_storage
  max_allocated_storage = 100
  storage_type          = "gp3"
  storage_encrypted     = true

  db_name  = var.database_name
  username = var.master_username
  port     = 5432

  manage_master_user_password         = true
  iam_database_authentication_enabled = true

  monitoring_interval = var.monitoring_interval

  monitoring_role_arn = var.monitoring_interval > 0 ? (
    aws_iam_role.monitoring[0].arn
  ) : null

  performance_insights_enabled = var.performance_insights_enabled

  performance_insights_kms_key_id = (
    var.performance_insights_enabled ?
    var.performance_insights_kms_key_id : null
  )

  performance_insights_retention_period = (
    var.performance_insights_enabled ? 7 : null
  )

  database_insights_mode = "standard"

  parameter_group_name = aws_db_parameter_group.main.name

  depends_on = [
    aws_iam_role_policy_attachment.monitoring
  ]

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = var.security_group_ids

  publicly_accessible = false
  multi_az            = var.multi_az

  backup_retention_period = var.backup_retention_period
  backup_window           = "18:00-19:00"
  maintenance_window      = "sun:20:00-sun:21:00"

  auto_minor_version_upgrade = true
  apply_immediately          = false

  deletion_protection       = var.deletion_protection
  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.name}-final-snapshot"

  copy_tags_to_snapshot = true

  enabled_cloudwatch_logs_exports = [
    "postgresql",
    "upgrade"
  ]

  tags = merge(var.tags, {
    Name = "${var.name}-postgres"
  })
}



