# EKS cluster with Terraform

This configuration creates a VPC with public and private subnets, an EKS cluster,
an EKS managed node group, and these EKS managed add-ons:

- Amazon VPC CNI
- CoreDNS
- kube-proxy
- EKS Pod Identity Agent
- AWS EBS CSI driver

The EBS CSI driver uses an EKS Pod Identity association and the AWS-managed
`AmazonEBSCSIDriverPolicy`. Add other catalog add-ons only when needed; some
require additional IAM permissions, cluster settings, or workload configuration.

## Prerequisites

- Terraform 1.5 or later
- AWS credentials with permissions to create EKS, IAM, EC2/VPC, and related
  resources
- AWS CLI and an AWS-supported Kubernetes version in the selected region

## Configure and apply

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set `kubernetes_version` to an EKS-supported Kubernetes version for the
   selected region. Replace the example endpoint CIDR with your admin or VPN
   public IP range; do not leave the Kubernetes API endpoint open to the world.
3. Run:

   ```sh
   terraform init
   terraform fmt -check
   terraform validate
   terraform plan
   terraform apply
   ```

The add-on versions use `most_recent = true`, so Terraform selects the latest
version compatible with the selected EKS Kubernetes version.

The example uses a single NAT gateway to reduce cost. For higher availability,
configure one NAT gateway per Availability Zone. Review AWS costs before
applying; EKS, EC2, NAT gateways, and related resources incur charges.

After applying, use the `configure_kubectl` output to configure `kubectl`.
