variable "subnet_ids" {
  description = "Subnet IDs (at least two, in different availability zones) for the EKS cluster. Create them beforehand or reference them from a VPC module."
  type        = list(string)
}
