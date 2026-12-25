module "eks" {
  source = "../../../modules/eks-cluster"

  region                               = var.region
  cluster_name                         = var.cluster_name
  kubernetes_version                   = var.kubernetes_version
  cluster_endpoint_public_access_cidrs = var.cluster_endpoint_public_access_cidrs
  vpc_id                               = var.vpc_id
  private_subnet_ids                   = var.private_subnet_ids
}
