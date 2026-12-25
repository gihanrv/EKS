variable "region" {
  description = "AWS region for the VPC."
  type        = string
}

variable "cluster_name" {
  description = "Name used to tag the VPC and related resources."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDR blocks, one for each selected Availability Zone."
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDR blocks, one for each selected Availability Zone."
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "Whether to share one NAT gateway across all Availability Zones."
  type        = bool
  default     = true
}
