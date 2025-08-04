variable "public_vpc_name" {
  description = "Name for the private VPC"
  type        = string
}

variable "public_vpc_cidr" {
  description = "CIDR block for the public VPC"
  type        = string
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
}

variable "availability_zone" {
  description = "AZ for the public subnet"
  type        = string
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance"
  type        = string
}

variable "private_vpc_id" {
  description = "ID of the private VPC to peer with"
  type        = string
}

variable "ssm_instance_profile" {
  type = string
}
