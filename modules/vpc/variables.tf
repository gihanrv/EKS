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

  validation {
    condition     = length(var.private_subnet_cidrs) >= 2
    error_message = "At least two private subnet CIDR blocks are required."
  }
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDR blocks, one for each selected Availability Zone."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) == length(var.private_subnet_cidrs)
    error_message = "The number of public subnet CIDR blocks must match the number of private subnet CIDR blocks."
  }
}

variable "single_nat_gateway" {
  description = "Whether to share one NAT gateway across all Availability Zones."
  type        = bool
  default     = true
}
