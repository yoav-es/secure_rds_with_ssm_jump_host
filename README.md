# Secure RDS with SSM Jump Host

[![CI](https://github.com/yoav-es/secure_rds_with_ssm_jump_host/actions/workflows/ci.yml/badge.svg)](https://github.com/yoav-es/secure_rds_with_ssm_jump_host/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
![Terraform 1.5+](https://img.shields.io/badge/Terraform_1.5+-844FBA?logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-232F3E)

Terraform for a PostgreSQL database that has no route to or from the internet, reached only through an AWS Systems Manager (SSM) session on a jump host. No inbound port is open anywhere, and there are no SSH keys.

It recreates a task from a previous job. The code passes `terraform validate`, tflint and checkov in CI; it has not been deployed yet.

![Architecture](docs/architecture.png)

## How it works

- **Private VPC** (`10.0.0.0/16`): the database, in subnets in two availability zones (RDS requires two). It has no internet gateway or NAT, so nothing in it can reach the internet or be reached from it.
- **Public VPC** (`10.1.0.0/16`): the jump host. "Public" only means it can go *out* through an internet gateway, which the SSM agent needs to reach AWS. Its security group has no inbound rules.
- **VPC peering** joins the two VPCs. Each side has a route to the other's CIDR through the peering.
- **Security groups:**
  - jump host: no inbound; outbound HTTPS (443) to AWS and PostgreSQL (5432) to the private VPC only;
  - database: inbound 5432 from the jump host's subnet only. Security groups are stateful, so replies need no outbound rule.
  - Each VPC's default security group is emptied, so anything launched without a group gets no access.
- **SSM:** the jump host's IAM role has `AmazonSSMManagedInstanceCore`. The agent (preinstalled on Amazon Linux 2023) calls out to Systems Manager; your session is relayed through that connection.
- **Database:** encrypted, not publicly accessible. RDS generates the master password and keeps it in Secrets Manager, so it never appears in variables or in the Terraform state. IAM authentication is enabled too.

## Deploy

Requires Terraform 1.5+, the AWS CLI with credentials, and the [Session Manager plugin](https://docs.aws.amazon.com/systems-manager/latest/userguide/session-manager-working-with-install-plugin.html) for the AWS CLI.

```bash
cd main
terraform init
terraform apply          # every variable has a default; see main/variables.tf
```

Terraform prints the commands to use:

```bash
# A shell on the jump host
terraform output -raw connect_command

# Forward localhost:5432 to the database, then connect from your machine
terraform output -raw port_forward_command
aws secretsmanager get-secret-value --secret-id "$(terraform output -raw db_secret_arn)" \
  --query SecretString --output text      # the generated password
psql "host=localhost port=5432 user=dbadmin dbname=postgres sslmode=require"
```

When you are done:

```bash
terraform destroy
```

### Cost

Everything is small (`t3.micro`, `db.t3.micro`, 20 GB), but not free outside the AWS Free Tier: the public IPv4 address, the database and the secret are billed per hour or month. Destroy it after testing.

## Trade-offs

These are deliberate, and each is marked with a `checkov:skip` comment and its reason in the code:

- The jump host has a public IP, outbound only. The alternative is no public IP plus VPC interface endpoints for `ssm`, `ssmmessages` and `ec2messages`: more isolated, but about $20–30 a month.
- One availability zone for the database (no Multi-AZ), no deletion protection, and no final snapshot, so a demo is cheap and `terraform destroy` works.
- No flow logs, enhanced monitoring or CloudWatch log exports (they cost money).
- Two VPCs with peering was part of the original task. One VPC with a public and a private subnet would also work.

## Project structure

```
main/                 root module: wires the modules, peering and routes
  versions.tf         Terraform and provider versions, region, default tags
  variables.tf        settings, all with defaults
  outputs.tf          instance ID, DB endpoint, connect commands
modules/
  public_vpc/         VPC, internet gateway, subnet, jump host, its IAM role
  private_vpc/        VPC, subnets in two AZs, database security group
  rds/                DB subnet group and the PostgreSQL instance
docs/
  architecture.py     draws architecture.png (Python `diagrams` library)
```

## Checks

CI runs these on every push; locally:

```bash
terraform fmt -recursive -check
cd main && terraform init -backend=false && terraform validate
tflint --recursive
checkov -d . --framework terraform
```

See [CHANGELOG.md](CHANGELOG.md) for history.
