variable "region" {
  description = "AWS region for the instance. The default AMI is only valid in us-west-2."
  type        = string
  default     = "us-west-2"
}

variable "ami_id" {
  description = "AMI ID for the instance. It must exist in the selected region."
  type        = string
  default     = "ami-05bb35a4114ec471e"

  validation {
    condition     = can(regex("^ami-[0-9a-f]+$", var.ami_id))
    error_message = "ami_id must look like an AMI ID, for example ami-0123456789abcdef0."
  }
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t2.micro"
}

variable "name" {
  description = "Value of the Name tag."
  type        = string
  default     = "for my workload"
}
