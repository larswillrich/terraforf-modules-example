# Plan-only tests with a mocked provider: no AWS credentials and no resources are created.
mock_provider "aws" {}

variables {
  db_password = "correct-horse-battery"
}

run "defaults_match_original_configuration" {
  command = plan

  assert {
    condition     = aws_db_instance.default.engine == "mysql" && aws_db_instance.default.engine_version == "5.7"
    error_message = "The engine should stay MySQL 5.7 with the default settings."
  }

  assert {
    condition     = aws_db_instance.default.db_name == "mydb" && aws_db_instance.default.username == "foo"
    error_message = "Default database name and username should be unchanged."
  }
}

run "rejects_short_password" {
  command = plan

  variables {
    db_password = "short"
  }

  expect_failures = [
    var.db_password,
  ]
}

run "rejects_small_storage" {
  command = plan

  variables {
    allocated_storage = 5
  }

  expect_failures = [
    var.allocated_storage,
  ]
}
