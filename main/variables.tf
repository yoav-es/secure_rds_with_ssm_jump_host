variable "region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Name prefix for every resource"
  type        = string
  default     = "secure-db"
}

variable "public_vpc_cidr" {
  description = "CIDR block of the VPC that holds the jump host. Must not overlap the private VPC."
  type        = string
  default     = "10.1.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block of the jump host's subnet, inside public_vpc_cidr"
  type        = string
  default     = "10.1.1.0/24"
}

variable "private_vpc_cidr" {
  description = "CIDR block of the VPC that holds the database"
  type        = string
  default     = "10.0.0.0/16"
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks of the database subnets, one per availability zone (RDS needs at least two)"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "instance_type" {
  description = "EC2 instance type of the jump host"
  type        = string
  default     = "t3.micro"
}

variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_username" {
  description = "Master username of the database. The password is generated and kept in Secrets Manager."
  type        = string
  default     = "dbadmin"
}
