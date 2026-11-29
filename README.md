# Terraform Modules Example

A collection of small, independent Terraform examples for AWS. Each folder is a
standalone root module that can be initialised, planned and applied on its own.
The repository is meant as a learning and reference collection, not as a
production-ready module library.

## Contents

| Folder          | Resource(s)                                  | Region       |
|-----------------|----------------------------------------------|--------------|
| `ec2-instance/` | One `t2.micro` EC2 instance (fixed AMI)      | `us-west-2`  |
| `s3-bucket/`    | One private S3 bucket with tags              | `eu-central-1` |
| `mySQL/`        | One RDS MySQL 5.7 instance (`db.t2.micro`)   | `us-west-2`  |
| `kubernetes/`   | EKS cluster with its IAM role and policies   | `us-west-2`  |

## Project structure

```
.
├── .gitignore              # Ignores state, plan files, local .tfvars and .terraform/
├── ec2-instance/
│   ├── main.tf             # Provider and EC2 instance
│   └── versions.tf         # Terraform and AWS provider version constraints
├── s3-bucket/
│   ├── main.tf             # Provider and S3 bucket
│   ├── variable.tf         # Input variables
│   └── versions.tf
├── mySQL/
│   ├── main.tf             # Provider and RDS MySQL instance
│   ├── variables.tf        # Database username and (sensitive) password
│   └── versions.tf
└── kubernetes/
    ├── main.tf             # EKS cluster, IAM role and policy attachments
    ├── variables.tf        # Subnet IDs for the cluster
    └── versions.tf
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) 1.3.0 or newer
- An AWS account and credentials that Terraform can use (for example via
  `aws configure`, environment variables or an AWS SSO profile)
- AWS provider `~> 5.0` (downloaded automatically by `terraform init`)

## Usage

Run the commands inside the module folder you want to use:

```bash
cd <module-folder>
terraform init
terraform plan
terraform apply
terraform destroy   # remove the resources again when you are done
```

### Module-specific inputs

**`s3-bucket/`** requires four variables. The bucket name is built as
`<organization>-<organizationUnit>-<stage>-<bucket_suffix>`.

```bash
terraform apply \
  -var organization=acme \
  -var organizationUnit=data \
  -var account=123456789012 \
  -var stage=dev
```

**`mySQL/`** requires a database password. Pass it through the environment so it
never ends up in your shell history or in the repository:

```bash
export TF_VAR_db_password='<choose-a-strong-password>'
terraform apply
```

**`kubernetes/`** requires the IDs of at least two subnets in different
availability zones. The configuration does not create a VPC or subnets:

```bash
terraform apply -var 'subnet_ids=["subnet-aaaa1111","subnet-bbbb2222"]'
```

**`ec2-instance/`** has no inputs. The AMI ID is hard-coded and only valid in
`us-west-2`; update it when you change the region.

## Configuration

| Module          | Variable          | Required | Default                        | Description                                                    |
|-----------------|-------------------|----------|--------------------------------|----------------------------------------------------------------|
| `s3-bucket`     | `organization`    | yes      | -                              | Prefix of the bucket name                                      |
| `s3-bucket`     | `organizationUnit`| yes      | -                              | Second part of the bucket name                                 |
| `s3-bucket`     | `account`         | yes      | -                              | Currently unused                                               |
| `s3-bucket`     | `stage`           | yes      | -                              | Stage name, used in the bucket name and as `Environment` tag   |
| `s3-bucket`     | `bucket_suffix`   | no       | `123980123890982348263487`     | Makes the bucket name unique; changing it replaces the bucket  |
| `mySQL`         | `db_username`     | no       | `foo`                          | Master username of the database                                |
| `mySQL`         | `db_password`     | yes      | -                              | Master password (sensitive, never committed)                   |
| `kubernetes`    | `subnet_ids`      | yes      | -                              | Subnet IDs for the EKS cluster                                 |

Secrets are not stored in this repository. Supply sensitive values with
`TF_VAR_*` environment variables or a `terraform.tfvars` file. Any `*.tfvars`
file is ignored by Git.

## Notes and known limitations

- The examples create real, billable AWS resources. Run `terraform destroy`
  after experimenting.
- An earlier revision of this repository contained a hard-coded placeholder
  database password. It was removed, but it remains in the Git history. Do not
  reuse it, and rotate it if it was ever used for a real database.
- The RDS engine version `5.7` and the parameter group `default.mysql5.7` are
  end-of-life on Amazon RDS. Upgrade to a supported MySQL version before using
  this module for anything real.
- The S3 `acl` argument is deprecated in recent AWS provider versions. It still
  works with `~> 5.0`, but a bucket-policy or `aws_s3_bucket_acl` resource is the
  current approach.
- The EKS example references subnets through variables and does not create a
  VPC, IAM node group or kubeconfig setup. It shows only the control plane.
- No Terraform state backend is configured; state is stored locally in each
  module folder. Use a remote backend (for example S3 with DynamoDB locking) for
  shared environments.
- The `.terraform.lock.hcl` lock file is intentionally not ignored, so provider
  versions stay reproducible across machines.

## License

No license file is included in this repository. All rights are reserved by the
author unless a license is added later.
