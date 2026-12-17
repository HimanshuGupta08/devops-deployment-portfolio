data "aws_caller_identity" "current" {}

module "rds" {
  performance_insights_kms_key_id = module.kms_rds.key_arn

  monitoring_interval          = 60
  performance_insights_enabled = true
  parameter_group_family       = "postgres17"
  log_statement                = "ddl"
  log_min_duration_statement   = 1000

  source = "../../modules/rds"

  name = "devops-portfolio-dev"

  subnet_ids = module.vpc.private_db_subnet_ids

  security_group_ids = [
    module.security_groups.db_security_group_id
  ]

  engine_version          = "17"
  instance_class          = "db.t4g.micro"
  allocated_storage       = 20
  database_name           = "appdb"
  master_username         = "dbadmin"
  multi_az                = true
  backup_retention_period = 7
  deletion_protection     = true

  tags = {
    Project     = "devops-portfolio"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

module "s3" {
  kms_key_arn = module.kms_s3.key_arn

  source = "../../modules/s3"

  bucket_name = "devops-portfolio-dev-artifacts-${data.aws_caller_identity.current.account_id}"

  noncurrent_version_retention_days = 30

  tags = {
    Project     = "devops-portfolio"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

output "rds_endpoint" {
  value = module.rds.db_endpoint
}

output "rds_secret_arn" {
  value = module.rds.master_secret_arn
}

output "artifact_bucket" {
  value = module.s3.bucket_id
}


