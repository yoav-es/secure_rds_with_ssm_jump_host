resource "aws_db_subnet_group" "db_subnet_group" {
    name       = "rds-subnet-group"
    subnet_ids = var.private_subnet_ids
    tags = {Name = "rds-subnet-group"}
}

resource "aws_db_instance" "default" {
    identifier = "my-db-instance"
    engine = "postgres"
    instance_class = "db.t3.micro"
    allocated_storage = 20
    username = var.db_username
    password = var.db_password
    db_subnet_group_name = aws_db_subnet_group.default.name
    vpc_security_group_ids = [var.db_security_group_id]
    skip_final_snapshot = true
    publicly_accessible = false
    multi_az = false
    deletion_protection = false
}

