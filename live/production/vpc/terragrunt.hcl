include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/vpc"
}

inputs = {
  vpc_cidr             = get_env("VPC_CIDR", "10.0.0.0/16")
  private_subnet_cidrs = split(",", get_env("VPC_PRIVATE_SUBNET_CIDRS", "10.0.0.0/20,10.0.16.0/20,10.0.32.0/20"))
  public_subnet_cidrs  = split(",", get_env("VPC_PUBLIC_SUBNET_CIDRS", "10.0.48.0/20,10.0.64.0/20,10.0.80.0/20"))
  single_nat_gateway   = get_env("VPC_SINGLE_NAT_GATEWAY", "true") == "true"
}
