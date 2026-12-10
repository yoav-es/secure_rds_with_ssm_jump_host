variable "name" {
  description = "Name prefix for resources"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR block of the jump host's subnet"
  type        = string
}

variable "availability_zone" {
  description = "AZ of the subnet"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "db_cidr" {
  description = "CIDR block of the database VPC, the only place the host may send PostgreSQL traffic"
  type        = string
}
