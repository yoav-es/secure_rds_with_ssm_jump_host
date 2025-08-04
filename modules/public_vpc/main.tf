#vpc
resource "aws_vpc" "public_vpc" {
    cidr_block = var.public_vpc_cidr
    tags = {
      Name        = "public-vpc"
      Environment = "dev"
    }
}

#subnet
resource "aws_subnet" "public_subnet" {
    vpc_id            = aws_vpc.public_vpc.id
    cidr_block        = var.public_subnet_cidr
    availability_zone = var.availability_zone
    tags = {
      Name        = "public-subnet"
      Environment = "dev"
    }
}

resource "aws_instance" "ssm_jump_host" {
  ami                         = var.ami_id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.public_subnet.id
  iam_instance_profile        = var.ssm_instance_profile
  associate_public_ip_address = false

  user_data = <<-EOF
              #!/bin/bash
              yum install -y amazon-ssm-agent
              systemctl enable amazon-ssm-agent
              systemctl start amazon-ssm-agent
              EOF

  tags = {
    Name        = "ssm-jump-host"
    Environment = "dev"
  }
}

resource "aws_vpc_peering_connection" "peer" {
    vpc_id        = aws_vpc.public_vpc.id
    peer_vpc_id   = var.private_vpc_id
    auto_accept   = true
    tags = {
      Name        = "public-to-private-peer"
      Environment = "dev"
    }
}

resource "aws_security_group" "jump_host_sg" {
    name        = "jump-host-sg"
    description = "Security group for SSM jump host"
    vpc_id      = aws_vpc.public_vpc.id

    # easy access for testing, no ingress for ssm 
    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
    ####tighter rules 
    # PostgreSQL to RDS
    # egress {
    # from_port       = 5432
    # to_port         = 5432
    # protocol        = "tcp"
    # security_groups = [module.private_vpc.private_base_sg_id]
    # }

    # # HTTPS to SSM endpoints (if using public internet)
    # egress {
    # from_port   = 443
    # to_port     = 443
    # protocol    = "tcp"
    # cidr_blocks = ["0.0.0.0/0"]
    # }

    tags = {
      Name        = "jump-host-sg"
      Environment = "dev"
    }
}