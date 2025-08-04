variable "private_vpc_name" {
  description = "Name for the private VPC"
  type        = string
}

variable "private_vpc_cidr" {
  description = "CIDR block for the private VPC"
  type        = string
}

variable "private_subnet_cidrs" {
  description = "List of CIDR blocks for private subnets"
  type        = list(string)
}

variable "availability_zones" {
  description = "AZs for the private subnets"
  type        = list(string)
}

variable "vpc_name" {
  description = "Name prefix for resources"
  type        = string
}

variable "peer_vpc_cidr" {
  description = "CIDR block of the peer VPC allowed to access RDS"
  type        = string
}

variable "jump_host_sg_id" {
  description = "Security group ID of the jump host in the public VPC"
  type        = string
}