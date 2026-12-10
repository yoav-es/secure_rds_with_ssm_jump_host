variable "name" {
  description = "Name prefix for resources"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets for the DB subnet group (two or more AZs)"
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security groups attached to the database"
  type        = list(string)
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
}

variable "db_username" {
  description = "Master username"
  type        = string
}
