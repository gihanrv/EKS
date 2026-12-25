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

moved {
  from = module.vpc
  to   = module.vpc.module.vpc
}

moved {
  from = module.eks
  to   = module.eks.module.eks
}

moved {
  from = aws_iam_role.ebs_csi
  to   = module.eks.aws_iam_role.ebs_csi
}

moved {
  from = aws_iam_role_policy_attachment.ebs_csi
  to   = module.eks.aws_iam_role_policy_attachment.ebs_csi
}

moved {
  from = aws_eks_pod_identity_association.ebs_csi
  to   = module.eks.aws_eks_pod_identity_association.ebs_csi
}

module "vpc" {
  source = "../../modules/vpc"

  cluster_name         = var.cluster_name
  vpc_cidr             = var.vpc_cidr
  private_subnet_cidrs = var.private_subnet_cidrs
  public_subnet_cidrs  = var.public_subnet_cidrs
  single_nat_gateway   = var.single_nat_gateway
}

module "eks" {
  source = "../../modules/eks-cluster"

  region                               = var.region
  cluster_name                         = var.cluster_name
  kubernetes_version                   = var.kubernetes_version
  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs
  vpc_id                               = module.vpc.vpc_id
  private_subnet_ids                   = module.vpc.private_subnet_ids
}
