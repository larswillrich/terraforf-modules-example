variable "organization" {
  description = "Organization name, used as prefix of the bucket name."
  type        = string
}
variable "organizationUnit" {
  description = "Organization unit name, used in the bucket name."
  type        = string
}
variable "account" {
  description = "Account name (currently not used in the configuration)."
  type        = string
}
variable "stage" {
  description = "Deployment stage, e.g. dev, test or prod. Used in the bucket name and as Environment tag."
  type        = string
}
variable "bucket_suffix" {
  description = "Numeric suffix that makes the bucket name unique. Changing it forces a new bucket."
  type        = string
  default     = "123980123890982348263487"
}
