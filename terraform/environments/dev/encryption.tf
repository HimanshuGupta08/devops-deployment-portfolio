module "kms_rds" {
  source = "../../modules/kms"

  name        = "devops-portfolio-dev-rds-insights"
  description = "Encryption key for RDS Performance Insights"

  tags = {
    Project     = "devops-portfolio"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

module "kms_s3" {
  source = "../../modules/kms"

  name        = "devops-portfolio-dev-artifacts"
  description = "Encryption key for S3 deployment artifacts"

  tags = {
    Project     = "devops-portfolio"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}
