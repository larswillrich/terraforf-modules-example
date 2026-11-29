variable "region" {
  description = "AWS region for the database."
  type        = string
  default     = "us-west-2"
}

variable "db_name" {
  description = "Name of the initial database created in the instance."
  type        = string
  default     = "mydb"
}

variable "db_username" {
  description = "Master username for the RDS MySQL instance."
  type        = string
  default     = "foo"
}

variable "db_password" {
  description = "Master password for the RDS MySQL instance (at least 8 characters). Provide it via TF_VAR_db_password or a non-committed .tfvars file."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 8
    error_message = "db_password must be at least 8 characters long (RDS requirement)."
  }
}

variable "instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t2.micro"
}

variable "allocated_storage" {
  description = "Storage in GiB. RDS requires at least 20 GiB for gp2."
  type        = number
  default     = 20

  validation {
    condition     = var.allocated_storage >= 20
    error_message = "allocated_storage must be at least 20 GiB."
  }
}

variable "skip_final_snapshot" {
  description = "Skip the final snapshot on destroy. Keeps 'terraform destroy' working for this example; set to false for anything real."
  type        = bool
  default     = true
}
