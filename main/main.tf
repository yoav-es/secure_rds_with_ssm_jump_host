module "private_vpc" {
    source                = "../modules/private_vpc"
    private_vpc_name      = var.private_vpc_name
    vpc_name              = var.vpc_name
    private_vpc_cidr      = var.private_vpc_cidr
    private_subnet_cidrs  = var.private_subnet_cidrs
    availability_zones    = var.availability_zones
    peer_vpc_cidr         = var.public_vpc_cidr
    jump_host_sg_id       = aws_security_group.jump_host_sg.id
}

module "public_vpc" {
  source              = "../modules/public_vpc"
  public_vpc_name     = var.public_vpc_name
  public_vpc_cidr     = var.public_vpc_cidr
  public_subnet_cidr  = var.public_subnet_cidr
  availability_zone   = var.availability_zones
  ami_id              = var.ami_id
  ssm_instance_profile = aws_iam_instance_profile.ssm_profile
  private_vpc_id = module.private_vpc.private_vpc_id
}

module "rds" {
  source               = "../modules/rds"
  private_subnet_ids   = module.private_vpc.private_subnet_ids
  db_username          = var.db_username
  db_password          = var.db_password
  db_security_group_id = aws_security_group.rds_sg.id
}

resource "aws_route_table" "public_rt" {
    vpc_id = module.public_vpc.public_vpc_id
    
    route {
        cidr_block = var.private_vpc_cidr
        vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
    }

    tags = {Name = "${var.vpc_name}-public-rt"}
}

resource "aws_route_table_association" "public_subnet_assoc" {
    subnet_id = module.public_vpc.public_subnet_id
    route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table" "private_rt" {
    vpc_id = module.private_vpc.private_vpc_id

    route {
        cidr_block = var.public_vpc_cidr
        vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
    }

    tags = {Name = "${var.vpc_name}-private-rt"}
}

resource "aws_route_table_association" "private_subnet_assoc" {
    subnet_id = module.private_vpc.private_subnet_id
    route_table_id = aws_route_table.private_rt.id
}

resource "aws_iam_role" "ssm_role" {
    name = "${var.vpc_name}-ssm-role"

    assume_role_policy = jsonencode({
        Version = "2012-10-17",
        Statement = [{
            Effect = "Allow",
            Principal = {
                Service = "ec2.amazonaws.com"
            }
            Action = "sts:AssumeRole"
        }]
    })
}

resource "aws_iam_role_policy_attachment" "ssm_attach" {
  role       = aws_iam_role.ssm_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ssm_profile" {
    name = "${var.vpc_name}-ssm-profile"
    role = aws_iam_role.ssm_role.name  
}
