# EKS with Terraform and Terragrunt

This repository keeps reusable Terraform modules in `modules/vpc` and
`modules/eks-cluster`. The production root module in `live/production` composes
them, and Terragrunt provides S3 remote state configuration. The VPC and EKS
resources remain in the same production state.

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

Then deploy the production unit:

```sh
cd live/production
terragrunt init
terragrunt plan
terragrunt apply
```

The add-on versions use `most_recent = true`, selecting the latest version
compatible with the chosen Kubernetes version. The S3 state key is derived from
the unit path, so additional environment directories can use the shared root
configuration without sharing state.

The example uses one NAT gateway to reduce cost. Set
`VPC_SINGLE_NAT_GATEWAY="false"` to use one NAT gateway per Availability Zone
for higher availability. Review AWS costs before applying; EKS, EC2, NAT
gateways, and related resources incur charges.
