locals {
  state_bucket = get_env("TG_STATE_BUCKET")
  state_region = get_env("TG_STATE_REGION", "us-east-1")
}

inputs = {
  region       = get_env("AWS_REGION", "us-east-1")
  cluster_name = get_env("EKS_CLUSTER_NAME", "production-eks")
}

generate "aws_provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"

  contents = <<EOF
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}
EOF
}

remote_state {
  backend = "s3"

  config = {
    bucket       = local.state_bucket
    key          = "${path_relative_to_include()}/terraform.tfstate"
    region       = local.state_region
    encrypt      = true
    use_lockfile = true
  }
}
