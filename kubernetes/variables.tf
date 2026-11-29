variable "region" {
  description = "AWS region for the EKS cluster."
  type        = string
  default     = "us-west-2"
}

variable "cluster_name" {
  description = "Name of the EKS cluster. The IAM role is named eks-cluster-<cluster_name>."
  type        = string
  default     = "example"

  validation {
    condition     = can(regex("^[0-9A-Za-z][A-Za-z0-9_-]*$", var.cluster_name))
    error_message = "cluster_name must start with a letter or digit and contain only letters, digits, hyphens and underscores."
  }
}

variable "subnet_ids" {
  description = "Subnet IDs (at least two, in different availability zones) for the EKS cluster. Create them beforehand or reference them from a VPC module."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "EKS requires at least two subnets in different availability zones."
  }
}
