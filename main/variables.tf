# main/variables.tf

variable "private_vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "private_subnet_cidrs" {
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "availability_zones" {
  default = ["us-east-1a", "us-east-1b"]
}

variable "vpc_name" {
  default = "secure-db"
}

variable "peer_vpc_cidr" {
  default = "10.2.0.0/16"
}

variable "public_vpc_cidr" {
  description = "CIDR block for the public VPC"
  type        = string
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "public_vpc_name" {
  description = "Name for the public VPC"
  type        = string
}

variable "private_vpc_name" {
  description = "Name for the private VPC"
  type        = string
}

variable "db_username" {
  type        = string
  description = "Master username for the RDS instance-use environment variables"
}

variable "db_password" {
  type        = string
  description = "Master password for the RDS instance-use environment variables"
  sensitive   = true
}