variable "region" {
  description = "AWS region for the cluster."
  type        = string
}

variable "cluster_name" {
  description = "Name for the EKS cluster and related resources."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version supported by EKS in the selected region."
  type        = string
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "CIDR blocks allowed to reach the public Kubernetes API endpoint."
  type        = list(string)
}
