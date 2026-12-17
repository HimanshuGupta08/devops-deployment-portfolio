module "logging" {
  source = "../../modules/logging"

  bucket_name = "devops-portfolio-dev-logs-${data.aws_caller_identity.current.account_id}"

  artifact_bucket_id  = module.s3.bucket_id
  artifact_bucket_arn = module.s3.bucket_arn

  vpc_id         = module.vpc.vpc_id
  retention_days = 30

  tags = {
    Project     = "devops-portfolio"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

output "logging_bucket" {
  value = module.logging.bucket_id
}

output "vpc_flow_log_id" {
  value = module.logging.vpc_flow_log_id
}
