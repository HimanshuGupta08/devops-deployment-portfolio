data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

module "ec2" {
  source = "../../modules/ec2"

  name          = "devops-portfolio-dev"
  ami_id        = nonsensitive(data.aws_ssm_parameter.al2023.value)
  instance_type = "t3.micro"

  security_group_ids = [
    module.security_groups.app_security_group_id
  ]

  instance_profile_name = module.iam.ec2_instance_profile_name

  root_volume_size = 20

  tags = {
    Project     = "devops-portfolio"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

module "alb" {
  access_logs_bucket = module.logging.bucket_id
  access_logs_prefix = "alb"

  certificate_arn = var.acm_certificate_arn
  ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-2021-06"

  source = "../../modules/alb"

  name       = "devops-portfolio-dev"
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.public_subnet_ids

  security_group_ids = [
    module.security_groups.alb_security_group_id
  ]

  health_check_path = "/nginx-health"
  app_port          = 80

  tags = {
    Project     = "devops-portfolio"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}

module "asg" {
  source = "../../modules/asg"

  name       = "devops-portfolio-dev"
  subnet_ids = module.vpc.private_app_subnet_ids

  launch_template_id      = module.ec2.launch_template_id
  launch_template_version = module.ec2.launch_template_version

  target_group_arns = [
    module.alb.target_group_arn
  ]

  min_size         = 2
  desired_capacity = 2
  max_size         = 4
  cpu_target       = 60

  tags = {
    Project     = "devops-portfolio"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }

  depends_on = [module.alb, module.iam]
}

output "alb_dns_name" {
  value = module.alb.alb_dns_name
}

output "asg_name" {
  value = module.asg.asg_name
}

output "launch_template_id" {
  value = module.ec2.launch_template_id
}



