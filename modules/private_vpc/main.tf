# The database's VPC: no internet gateway and no NAT, so nothing in it can
# reach or be reached from the internet. Its only way out is the peering.

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "${var.name}-private-vpc" }

  #checkov:skip=CKV2_AWS_11:Flow logs cost money; left out of this demo
}

# Take over the VPC's default security group and leave it with no rules,
# so anything launched without a group gets no access at all.
resource "aws_default_security_group" "this" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${var.name}-default-sg-locked" }
}

# RDS requires subnets in at least two availability zones.
resource "aws_subnet" "this" {
  count = length(var.subnet_cidrs)

  vpc_id            = aws_vpc.this.id
  cidr_block        = var.subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = { Name = "${var.name}-private-subnet-${count.index + 1}" }
}

# One route table for all the subnets: the database can sit in any of them.
resource "aws_route_table" "this" {
  vpc_id = aws_vpc.this.id

  tags = { Name = "${var.name}-private-rt" }
}

resource "aws_route_table_association" "this" {
  count = length(aws_subnet.this)

  subnet_id      = aws_subnet.this[count.index].id
  route_table_id = aws_route_table.this.id
}

# Attached to the database. Only the jump host's subnet may connect, only on 5432.
# Security groups are stateful: replies go back without an egress rule.
resource "aws_security_group" "db" {
  #checkov:skip=CKV2_AWS_5:Attached to the database in the rds module
  name        = "${var.name}-db-sg"
  description = "PostgreSQL from the jump host subnet only"
  vpc_id      = aws_vpc.this.id

  ingress {
    description = "PostgreSQL from the jump host subnet"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  tags = { Name = "${var.name}-db-sg" }
}
