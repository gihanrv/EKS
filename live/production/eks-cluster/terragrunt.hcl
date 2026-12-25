include "root" {
  path = find_in_parent_folders()
}

dependency "vpc" {
  config_path = "../vpc"
}

inputs = {
  kubernetes_version                   = get_env("EKS_CLUSTER_VERSION")
  cluster_endpoint_public_access_cidrs = split(",", get_env("EKS_API_ALLOWED_CIDRS"))
  vpc_id                               = dependency.vpc.outputs.vpc_id
  private_subnet_ids                   = dependency.vpc.outputs.private_subnet_ids
}
