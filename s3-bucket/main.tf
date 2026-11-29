provider "aws" {
  region = "eu-central-1"
}

resource "aws_s3_bucket" "bucket" {
  bucket = "${var.organization}-${var.organizationUnit}-${var.stage}-${var.bucket_suffix}"
  acl    = "private"

  tags = {
    Name        = "s3 bucket"
    Environment = var.stage
  }
}
