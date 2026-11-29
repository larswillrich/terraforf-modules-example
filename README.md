# Terraform Modules Example

A collection of small, independent Terraform examples for AWS. Each folder is a
standalone root module that can be initialised, planned and applied on its own.
The repository is meant as a learning and reference collection, not as a
production-ready module library.

## Contents

| Folder          | Resource(s)                                  | Default region |
|-----------------|----------------------------------------------|----------------|
| `ec2-instance/` | One `t2.micro` EC2 instance (fixed AMI)      | `us-west-2`    |
| `s3-bucket/`    | One private S3 bucket with tags              | `eu-central-1` |
| `mySQL/`        | One RDS MySQL 5.7 instance (`db.t2.micro`)   | `us-west-2`    |
| `kubernetes/`   | EKS cluster with its IAM role and policies   | `us-west-2`    |

## Project structure

```
.
├── .github/
│   ├── dependabot.yml      # Weekly dependency updates (Terraform and GitHub Actions)
│   └── workflows/ci.yml    # fmt check, validate and test for every module
├── .gitignore              # Ignores state, plan files, local .tfvars and .terraform/
├── ec2-instance/
│   ├── main.tf             # Provider and EC2 instance
│   ├── variables.tf        # Region, AMI, instance type, Name tag
│   ├── outputs.tf          # Instance ID, public and private IP
│   ├── versions.tf         # Terraform and AWS provider version constraints
│   └── tests/              # Plan-only tests (terraform test)
├── s3-bucket/
│   ├── main.tf             # Provider and S3 bucket
│   ├── variables.tf        # Input variables with validation
│   ├── outputs.tf          # Bucket name and ARN
│   ├── versions.tf
│   └── tests/
├── mySQL/
│   ├── main.tf             # Provider and RDS MySQL instance
│   ├── variables.tf        # Credentials, storage, instance class (with validation)
│   ├── outputs.tf          # Database address and port
│   ├── versions.tf
│   └── tests/
└── kubernetes/
    ├── main.tf             # EKS cluster, IAM role and policy attachments
    ├── variables.tf        # Region, cluster name, subnet IDs (with validation)
    ├── outputs.tf          # Cluster name, endpoint, ARNs
    ├── versions.tf
    └── tests/
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) 1.7.0 or newer
  (needed for `terraform test` and mocked providers)
- An AWS account and credentials that Terraform can use (for example via
  `aws configure`, environment variables or an AWS SSO profile). Only needed for
  `plan` and `apply`; `validate` and `terraform test` run without AWS access.
- AWS provider `~> 6.74` (downloaded automatically by `terraform init`)

## Usage

Run the commands inside the module folder you want to use:

```bash
cd <module-folder>
terraform init
terraform plan
terraform apply
terraform output    # show the values exported by the module
terraform destroy   # remove the resources again when you are done
```

Every module exposes its main inputs as variables with defaults that reproduce
the original configuration. Override them with `-var` or a `*.tfvars` file.

### Module-specific inputs

**`s3-bucket/`** requires four variables. The bucket name is built as
`<organization>-<organizationUnit>-<stage>-<bucket_suffix>`. Names are validated
against the S3 naming rules (lowercase letters, digits and hyphens).

```bash
terraform apply \
  -var organization=acme \
  -var organizationUnit=data \
  -var account=123456789012 \
  -var stage=dev
```

Add `-var force_destroy=true` if the bucket should be emptied on `destroy`.

**`mySQL/`** requires a database password of at least 8 characters. Pass it
through the environment so it never ends up in your shell history or in the
repository:

```bash
export TF_VAR_db_password='<choose-a-strong-password>'
terraform apply
```

Storage must be at least 20 GiB. `skip_final_snapshot` defaults to `true`, so
`terraform destroy` works without a snapshot name; set it to `false` for real
databases.

**`kubernetes/`** requires the IDs of at least two subnets in different
availability zones. The configuration does not create a VPC or subnets:

```bash
terraform apply -var 'subnet_ids=["subnet-aaaa1111","subnet-bbbb2222"]'
```

**`ec2-instance/`** has no required inputs. The AMI ID is hard-coded as a default
and is only valid in `us-west-2`; pass `-var ami_id=...` and `-var region=...`
when you change the region.

## Outputs

| Module        | Outputs                                                        |
|---------------|----------------------------------------------------------------|
| `ec2-instance`| `instance_id`, `public_ip`, `private_ip`                       |
| `s3-bucket`   | `bucket_name`, `bucket_arn`                                    |
| `mySQL`       | `address`, `port`                                              |
| `kubernetes`  | `cluster_name`, `cluster_endpoint`, `cluster_arn`, `cluster_role_arn` |

## Configuration

| Module          | Variable           | Required | Default                    | Description                                                                 |
|-----------------|--------------------|----------|----------------------------|-----------------------------------------------------------------------------|
| `ec2-instance`  | `region`           | no       | `us-west-2`                | AWS region                                                                  |
| `ec2-instance`  | `ami_id`           | no       | `ami-05bb35a4114ec471e`    | AMI ID, must exist in the region                                            |
| `ec2-instance`  | `instance_type`    | no       | `t2.micro`                 | EC2 instance type                                                           |
| `ec2-instance`  | `name`             | no       | `for my workload`          | Value of the `Name` tag                                                     |
| `s3-bucket`     | `region`           | no       | `eu-central-1`             | AWS region                                                                  |
| `s3-bucket`     | `organization`     | yes      | -                          | Prefix of the bucket name                                                   |
| `s3-bucket`     | `organizationUnit` | yes      | -                          | Second part of the bucket name                                              |
| `s3-bucket`     | `account`          | yes      | -                          | Currently unused                                                            |
| `s3-bucket`     | `stage`            | yes      | -                          | Stage name, used in the bucket name and as `Environment` tag               |
| `s3-bucket`     | `bucket_suffix`    | no       | `123980123890982348263487` | Digits that make the bucket name unique; changing it replaces the bucket    |
| `s3-bucket`     | `force_destroy`    | no       | `false`                    | Empty the bucket on destroy                                                 |
| `mySQL`         | `region`           | no       | `us-west-2`                | AWS region                                                                  |
| `mySQL`         | `db_name`          | no       | `mydb`                     | Initial database name                                                       |
| `mySQL`         | `db_username`      | no       | `foo`                      | Master username of the database                                             |
| `mySQL`         | `db_password`      | yes      | -                          | Master password, at least 8 characters (sensitive, never committed)         |
| `mySQL`         | `instance_class`   | no       | `db.t2.micro`              | RDS instance class                                                          |
| `mySQL`         | `allocated_storage`| no       | `20`                       | Storage in GiB, minimum 20                                                  |
| `mySQL`         | `skip_final_snapshot` | no    | `true`                     | Skip the final snapshot on destroy                                          |
| `kubernetes`    | `region`           | no       | `us-west-2`                | AWS region                                                                  |
| `kubernetes`    | `cluster_name`     | no       | `example`                  | EKS cluster name; the IAM role is `eks-cluster-<cluster_name>`              |
| `kubernetes`    | `subnet_ids`       | yes      | -                          | At least two subnet IDs in different availability zones                     |

Secrets are not stored in this repository. Supply sensitive values with
`TF_VAR_*` environment variables or a `terraform.tfvars` file. Any `*.tfvars`
file is ignored by Git.

## Tests

Each module has a `tests/` folder with `terraform test` files. The tests use a
mocked AWS provider (`mock_provider "aws" {}`), so they only run a plan. They
need no AWS credentials and create no resources. They check that:

- the default values still produce the original configuration (names, engine,
  instance type, IAM role name),
- invalid input is rejected by the variable validation rules (AMI format, S3
  naming, database password length and storage size, subnet count, EKS name).

Run them from the module folder after `terraform init`:

```bash
cd <module-folder>
terraform init -backend=false
terraform test
```

## Continuous integration

`.github/workflows/ci.yml` runs on every push and pull request:

1. `terraform fmt -check -recursive` on the whole repository.
2. For each module (`ec2-instance`, `s3-bucket`, `mySQL`, `kubernetes`):
   `terraform init -backend=false`, `terraform validate` and `terraform test`.

The workflow uses Terraform 1.9.8 and does not need AWS credentials.
`.github/dependabot.yml` opens weekly update pull requests for the Terraform
providers of each module and for the GitHub Actions used in the workflow.

## Notes and known limitations

- The examples create real, billable AWS resources. Run `terraform destroy`
  after experimenting.
- An earlier revision of this repository contained a hard-coded placeholder
  database password. It was removed, but it remains in the Git history. Do not
  reuse it, and rotate it if it was ever used for a real database.
- The RDS engine version `5.7` and the parameter group `default.mysql5.7` are
  end-of-life on Amazon RDS. Upgrade to a supported MySQL version before using
  this module for anything real.
- The S3 `acl` argument is deprecated in the AWS provider `~> 6.74`. It is still
  accepted and only produces a deprecation warning; the `aws_s3_bucket_acl`
  resource is the current approach.
- The EKS example references subnets through variables and does not create a
  VPC, IAM node group or kubeconfig setup. It shows only the control plane.
- No Terraform state backend is configured; state is stored locally in each
  module folder. Use a remote backend (for example S3 with DynamoDB locking) for
  shared environments.
- The `.terraform.lock.hcl` lock file is intentionally not ignored, so provider
  versions stay reproducible across machines.
- The tests only check plans against a mocked provider. They do not prove that
  AWS accepts the configuration; `terraform plan` against a real account is
  still the final check.

## License

No license file is included in this repository. All rights are reserved by the
author unless a license is added later.
