terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0, < 7.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

module "vpc" {
  source = "../../modules/vpc"

  project_name = "devops-portfolio"
  environment  = "dev"
  vpc_cidr     = "10.0.0.0/16"

  availability_zones = [
    "ap-south-1a",
    "ap-south-1b"
  ]

  enable_nat_gateway = false

  tags = {
    Purpose = "Portfolio"
    Owner   = "DevOps"
  }
}

output "network" {
  value = module.vpc
}

module "security_groups" {
  source = "../../modules/security-groups"

  project_name = "devops-portfolio"
  environment  = "dev"
  vpc_id       = module.vpc.vpc_id

  app_port = 80
  db_port  = 5432

  allowed_web_cidrs = ["0.0.0.0/0"]

  tags = {
    Purpose = "Portfolio"
  }
}

module "iam" {
  source = "../../modules/iam"

  project_name = "devops-portfolio"
  environment  = "dev"

  tags = {
    Purpose = "Portfolio"
  }
}

output "security_groups" {
  value = module.security_groups
}

output "iam" {
  value = module.iam
}