# Two VPCs joined by peering:
#   public VPC  - the jump host; outbound internet only, so the SSM agent can reach AWS
#   private VPC - the database; no internet at all
# You reach the database through an SSM session on the jump host. No inbound
# port is open anywhere.

data "aws_availability_zones" "available" {
  #checkov:skip=CKV_AWS_394:Only the first zones are used (see local.azs), so new zones change nothing
  state = "available"
}

locals {
  azs = slice(data.aws_availability_zones.available.names, 0, length(var.private_subnet_cidrs))
}

module "public_vpc" {
  source = "../modules/public_vpc"

  name              = var.name
  vpc_cidr          = var.public_vpc_cidr
  subnet_cidr       = var.public_subnet_cidr
  availability_zone = local.azs[0]
  instance_type     = var.instance_type
  db_cidr           = var.private_vpc_cidr
}

module "private_vpc" {
  source = "../modules/private_vpc"

  name               = var.name
  vpc_cidr           = var.private_vpc_cidr
  subnet_cidrs       = var.private_subnet_cidrs
  availability_zones = local.azs
  # Only the jump host's subnet may reach the database port.
  allowed_cidr = var.public_subnet_cidr
}

module "rds" {
  source = "../modules/rds"

  name               = var.name
  subnet_ids         = module.private_vpc.subnet_ids
  security_group_ids = [module.private_vpc.db_security_group_id]
  instance_class     = var.db_instance_class
  db_username        = var.db_username
}

# Peering: both VPCs are in the same account and region, so it can be accepted here.
resource "aws_vpc_peering_connection" "peer" {
  vpc_id      = module.public_vpc.vpc_id
  peer_vpc_id = module.private_vpc.vpc_id
  auto_accept = true

  tags = { Name = "${var.name}-peer" }
}

# Each side needs a route to the other side's CIDR through the peering.
resource "aws_route" "public_to_private" {
  route_table_id            = module.public_vpc.route_table_id
  destination_cidr_block    = var.private_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
}

resource "aws_route" "private_to_public" {
  route_table_id            = module.private_vpc.route_table_id
  destination_cidr_block    = var.public_vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
}
