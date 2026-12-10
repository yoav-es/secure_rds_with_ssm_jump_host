variable "name" {
  description = "Name prefix for resources"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
}

variable "subnet_cidrs" {
  description = "CIDR blocks of the subnets, one per availability zone"
  type        = list(string)
}

variable "availability_zones" {
  description = "AZs of the subnets, same order as subnet_cidrs"
  type        = list(string)
}

variable "allowed_cidr" {
  description = "The only CIDR block allowed to connect to the database port"
  type        = string
}
