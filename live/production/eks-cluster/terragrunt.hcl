include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/eks-cluster"
}

dependency "vpc" {
  config_path = "../vpc"

  mock_outputs = {
    vpc_id             = "vpc-00000000000000000"
    private_subnet_ids = ["subnet-00000000000000000", "subnet-00000000000000001"]
  }

  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

inputs = {
  kubernetes_version                   = get_env("EKS_CLUSTER_VERSION")
  cluster_endpoint_public_access_cidrs = split(",", get_env("EKS_API_ALLOWED_CIDRS"))
  vpc_id                               = dependency.vpc.outputs.vpc_id
  private_subnet_ids                   = dependency.vpc.outputs.private_subnet_ids
}
