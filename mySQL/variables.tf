variable "db_username" {
  description = "Master username for the RDS MySQL instance."
  type        = string
  default     = "foo"
}

variable "db_password" {
  description = "Master password for the RDS MySQL instance. Provide it via TF_VAR_db_password or a non-committed .tfvars file."
  type        = string
  sensitive   = true
}
