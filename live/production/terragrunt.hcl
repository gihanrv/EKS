include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../modules/eks-cluster"
}

inputs = {
  region                               = get_env("AWS_REGION", "us-east-1")
  cluster_name                         = get_env("EKS_CLUSTER_NAME", "production-eks")
  kubernetes_version                   = get_env("EKS_CLUSTER_VERSION")
  cluster_endpoint_public_access_cidrs = split(",", get_env("EKS_API_ALLOWED_CIDRS"))
}
