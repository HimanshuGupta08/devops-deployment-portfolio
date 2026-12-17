module "waf" {
  source = "../../modules/waf"

  name       = "devops-portfolio-dev-waf"
  alb_arn    = module.alb.alb_arn
  count_mode = true

  tags = {
    Project     = "devops-portfolio"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

output "waf_web_acl_arn" {
  value = module.waf.web_acl_arn
}
