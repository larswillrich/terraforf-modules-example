provider "aws" {
  region = var.region
}

resource "aws_s3_bucket" "bucket" {
  bucket        = "${var.organization}-${var.organizationUnit}-${var.stage}-${var.bucket_suffix}"
  acl           = "private"
  force_destroy = var.force_destroy

  tags = {
    Name        = "s3 bucket"
    Environment = var.stage
  }
}
