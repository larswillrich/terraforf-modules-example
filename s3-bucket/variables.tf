variable "region" {
  description = "AWS region for the bucket."
  type        = string
  default     = "eu-central-1"
}

variable "organization" {
  description = "Organization name, used as prefix of the bucket name. Lowercase letters, digits and hyphens only."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.organization))
    error_message = "organization must contain only lowercase letters, digits and hyphens (S3 bucket naming rules)."
  }
}

variable "organizationUnit" {
  description = "Organization unit name, used in the bucket name. Lowercase letters, digits and hyphens only."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.organizationUnit))
    error_message = "organizationUnit must contain only lowercase letters, digits and hyphens (S3 bucket naming rules)."
  }
}

variable "account" {
  description = "Account name (currently not used in the configuration)."
  type        = string
}

variable "stage" {
  description = "Deployment stage, e.g. dev, test or prod. Used in the bucket name and as Environment tag. Lowercase letters, digits and hyphens only."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.stage))
    error_message = "stage must contain only lowercase letters, digits and hyphens (S3 bucket naming rules)."
  }
}

variable "bucket_suffix" {
  description = "Numeric suffix that makes the bucket name unique. Changing it forces a new bucket."
  type        = string
  default     = "123980123890982348263487"

  validation {
    condition     = can(regex("^[0-9]+$", var.bucket_suffix))
    error_message = "bucket_suffix must consist of digits only."
  }
}

variable "force_destroy" {
  description = "Delete all objects in the bucket when the bucket is destroyed. Enable only for throw-away examples."
  type        = bool
  default     = false
}
