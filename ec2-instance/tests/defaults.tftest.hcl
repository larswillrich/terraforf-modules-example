# Plan-only tests with a mocked provider: no AWS credentials and no resources are created.
mock_provider "aws" {}

run "defaults_match_original_configuration" {
  command = plan

  assert {
    condition     = aws_instance.web.instance_type == "t2.micro"
    error_message = "The default instance type should be t2.micro."
  }

  assert {
    condition     = aws_instance.web.tags["Name"] == "for my workload"
    error_message = "The default Name tag should be unchanged."
  }
}

run "rejects_invalid_ami_id" {
  command = plan

  variables {
    ami_id = "not-an-ami"
  }

  expect_failures = [
    var.ami_id,
  ]
}
