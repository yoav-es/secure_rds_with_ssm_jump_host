# The jump host's VPC. "Public" means it can reach the internet outbound,
# which the SSM agent needs; nothing can connect in.

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${var.name}-public-vpc" }

  #checkov:skip=CKV2_AWS_11:Flow logs cost money; left out of this demo
}

# Take over the VPC's default security group and leave it with no rules,
# so anything launched without a group gets no access at all.
resource "aws_default_security_group" "this" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${var.name}-default-sg-locked" }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${var.name}-igw" }
}

resource "aws_subnet" "this" {
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.subnet_cidr
  availability_zone = var.availability_zone

  tags = { Name = "${var.name}-public-subnet" }
}

resource "aws_route_table" "this" {
  vpc_id = aws_vpc.this.id

  # Everything not local goes out through the internet gateway.
  # The route to the private VPC is added by the root module, through the peering.
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = { Name = "${var.name}-public-rt" }
}

resource "aws_route_table_association" "this" {
  subnet_id      = aws_subnet.this.id
  route_table_id = aws_route_table.this.id
}

# No ingress rules: SSM sessions are started by the agent calling out, so
# nothing has to connect in. Egress is limited to what the host needs.
resource "aws_security_group" "jump_host" {
  name        = "${var.name}-jump-host-sg"
  description = "SSM jump host: no inbound, HTTPS out to AWS, PostgreSQL to the DB VPC"
  vpc_id      = aws_vpc.this.id

  egress {
    description = "HTTPS to SSM and package repositories"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "PostgreSQL to the database VPC"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [var.db_cidr]
  }

  tags = { Name = "${var.name}-jump-host-sg" }
}

# Latest Amazon Linux 2023; it ships with the SSM agent installed and running.
data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "jump_host" {
  #checkov:skip=CKV_AWS_88:The public IP is outbound-only (no inbound rules); it is how the agent reaches SSM
  #checkov:skip=CKV_AWS_126:Detailed monitoring costs money; not needed for a jump host
  #checkov:skip=CKV_AWS_135:t3 instances are EBS-optimized by default
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.this.id
  vpc_security_group_ids = [aws_security_group.jump_host.id]
  iam_instance_profile   = aws_iam_instance_profile.ssm.name

  # A public IP is needed to reach SSM through the internet gateway.
  # The security group has no inbound rules, so nothing can use it to connect in.
  associate_public_ip_address = true

  metadata_options {
    http_tokens = "required" # IMDSv2 only
  }

  root_block_device {
    encrypted = true
  }

  tags = { Name = "${var.name}-jump-host" }
}
