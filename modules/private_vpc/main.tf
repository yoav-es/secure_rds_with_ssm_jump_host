resource "aws_vpc" "private_vpc" {
    cidr_block = var.private_vpc_cidr
    tags = { Name = "private-vpc" }
}


resource "aws_subnet" "private_subnets" {
  count             =  length(var.private_subnet_cidrs)
  vpc_id            = aws_vpc.private_vpc.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]
  tags = {
    Name = "private-subnet-${count.index + 1}"
  }
}


resource "aws_security_group" "private_base_sg" {
    name        = "${var.private_vpc_name}-base-sg"
    description = "Allow PostgreSQL access only from jump host"
    vpc_id      = aws_vpc.private_vpc.id

    ingress {
        description = "Allow PostgresSQLf from peer VPC"
        from_port   = 5432
        to_port     = 5432
        protocol    = "tcp"
        cidr_blocks = [var.jump_host_sg_id]
    }
    # easy access for testing
    egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    }
    #tighter rules 
    # egress {
    #     description = "Allow PostgreSQL responses to peer VPC"
    #     from_port   = 5432
    #     to_port     = 5432
    #     protocol    = "tcp"
    #     cidr_blocks = [var.peer_vpc_cidr]
    # }

    tags = {
        Name = "${var.private_vpc_name}-base-sg"
    }
}