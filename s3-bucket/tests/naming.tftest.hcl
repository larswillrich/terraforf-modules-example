# Plan-only tests with a mocked provider: no AWS credentials and no resources are created.
mock_provider "aws" {}

variables {
  organization     = "acme"
  organizationUnit = "data"
  account          = "123456789012"
  stage            = "dev"
}

run "bucket_name_is_built_from_inputs" {
  command = plan

  assert {
    condition     = aws_s3_bucket.bucket.bucket == "acme-data-dev-123980123890982348263487"
    error_message = "The bucket name should be <organization>-<organizationUnit>-<stage>-<bucket_suffix>."
  }

  assert {
    condition     = aws_s3_bucket.bucket.tags["Environment"] == "dev"
    error_message = "The Environment tag should equal the stage."
  }
}

run "rejects_uppercase_organization" {
  command = plan

  variables {
    organization = "Acme"
  }

  expect_failures = [
    var.organization,
  ]
}

run "rejects_non_numeric_suffix" {
  command = plan

  variables {
    bucket_suffix = "abc"
  }

  expect_failures = [
    var.bucket_suffix,
  ]
}
