# EKS with Terraform and Terragrunt

This repository keeps reusable Terraform modules in `modules/vpc` and
`modules/eks-cluster`. Production deploys them as separate Terragrunt units in
`live/production/vpc` and `live/production/eks-cluster`. Each unit has its own
S3 remote state; the EKS unit reads the VPC ID and private subnet IDs through a
Terragrunt dependency.

The root Terragrunt configuration supplies the shared AWS region and cluster
name, and generates the Terraform version and AWS provider configuration for
both units.

The live units use thin Terraform wrapper files to call their reusable modules.
This keeps the module addresses stable without Terraform `moved` blocks.

The VPC module creates public and private subnets. The EKS module accepts an
existing VPC ID and private subnet IDs, then creates an EKS cluster, a managed
node group, and these EKS managed add-ons:

- Amazon VPC CNI
- CoreDNS
- kube-proxy
- EKS Pod Identity Agent
- AWS EBS CSI driver

The EBS CSI driver uses an EKS Pod Identity association and the AWS-managed
`AmazonEBSCSIDriverPolicy`. Add other catalog add-ons only when needed; some
require additional IAM permissions, cluster settings, or workload configuration.

## Prerequisites

- Terraform 1.10 or later
- A compatible Terragrunt installation
- AWS CLI and credentials with permissions to create EKS, IAM, EC2/VPC, and
  related resources
- An existing S3 bucket for Terraform state. Enable bucket versioning, default
  encryption, and S3 Block Public Access.

## Configure and deploy

Export the deployment settings and replace the example values:

```sh
export TG_STATE_BUCKET="your-globally-unique-terraform-state-bucket"
export TG_STATE_REGION="us-east-1"
export AWS_REGION="us-east-1"
export EKS_CLUSTER_NAME="production-eks"
export EKS_CLUSTER_VERSION="1.XX"
export EKS_API_ALLOWED_CIDRS="203.0.113.10/32"
export VPC_CIDR="10.0.0.0/16"
export VPC_PRIVATE_SUBNET_CIDRS="10.0.0.0/20,10.0.16.0/20,10.0.32.0/20"
export VPC_PUBLIC_SUBNET_CIDRS="10.0.48.0/20,10.0.64.0/20,10.0.80.0/20"
export VPC_SINGLE_NAT_GATEWAY="true"
```

`EKS_CLUSTER_VERSION` must be a version currently supported by EKS in
`AWS_REGION`. Replace the example API endpoint CIDR with your admin or VPN
public IP range; do not expose the Kubernetes API endpoint to the world.
`TG_STATE_BUCKET` must already exist in `TG_STATE_REGION`.
Provide matching public and private subnet CIDR lists; each pair uses one
Availability Zone, and at least two pairs are required. The module selects the
first matching number of available Availability Zones in the region.

Deploy the VPC first, then the EKS cluster:

```sh
cd live/production/vpc
terragrunt init
terragrunt plan
terragrunt apply

cd ../eks-cluster
terragrunt init
terragrunt plan
terragrunt apply
```

Destroy in the reverse order: EKS first, then VPC. Each unit's state key is
derived from its path, so they can be planned, applied, and managed
independently.

If you already deployed from an earlier configuration, back up and migrate
the existing state into the VPC and EKS state keys before applying. Each
unit's state must contain resources at the addresses used by its wrapper
configuration; applying against an empty or mismatched state can create
duplicate infrastructure.

The add-on versions use `most_recent = true`, selecting the latest version
compatible with the chosen Kubernetes version.

The example uses one NAT gateway to reduce cost. Set
`VPC_SINGLE_NAT_GATEWAY="false"` to use one NAT gateway per Availability Zone
for higher availability. Review AWS costs before applying; EKS, EC2, NAT
gateways, and related resources incur charges.
