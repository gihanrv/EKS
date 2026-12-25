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

module "eks" {
  source = "../../../modules/eks-cluster"

  region                               = var.region
  cluster_name                         = var.cluster_name
  kubernetes_version                   = var.kubernetes_version
  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs
  vpc_id                               = var.vpc_id
  private_subnet_ids                   = var.private_subnet_ids
}
