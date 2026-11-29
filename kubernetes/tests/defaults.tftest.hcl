# Plan-only tests with a mocked provider: no AWS credentials and no resources are created.
mock_provider "aws" {}

variables {
  subnet_ids = ["subnet-aaaa1111", "subnet-bbbb2222"]
}

run "defaults_match_original_configuration" {
  command = plan

  assert {
    condition     = aws_eks_cluster.example.name == "example"
    error_message = "The default cluster name should be example."
  }

  assert {
    condition     = aws_iam_role.example.name == "eks-cluster-example"
    error_message = "The IAM role name should be derived from the cluster name."
  }
}

run "rejects_single_subnet" {
  command = plan

  variables {
    subnet_ids = ["subnet-aaaa1111"]
  }

  expect_failures = [
    var.subnet_ids,
  ]
}

run "rejects_invalid_cluster_name" {
  command = plan

  variables {
    cluster_name = "-bad name"
  }

  expect_failures = [
    var.cluster_name,
  ]
}
