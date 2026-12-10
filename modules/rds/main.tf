resource "aws_db_subnet_group" "this" {
  name       = "${var.name}-db-subnets"
  subnet_ids = var.subnet_ids

  tags = { Name = "${var.name}-db-subnets" }
}

resource "aws_db_instance" "this" {
  #checkov:skip=CKV_AWS_157:Multi-AZ doubles the cost; a demo runs in one AZ
  #checkov:skip=CKV_AWS_293:Deletion protection is off so terraform destroy works
  #checkov:skip=CKV_AWS_353:Performance Insights is not available on db.t3.micro
  #checkov:skip=CKV_AWS_118:Enhanced monitoring costs money; left out of this demo
  #checkov:skip=CKV_AWS_129:Log exports to CloudWatch cost money; left out of this demo
  #checkov:skip=CKV2_AWS_30:Query logging needs a parameter group and CloudWatch; left out of this demo
  identifier        = "${var.name}-postgres"
  engine            = "postgres"
  instance_class    = var.instance_class
  allocated_storage = 20
  storage_encrypted = true

  username = var.db_username
  # RDS generates the password and keeps it in Secrets Manager,
  # so it never appears in variables or in the Terraform state.
  manage_master_user_password = true
  # Users can also log in with short-lived IAM tokens instead of passwords.
  iam_database_authentication_enabled = true

  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = var.security_group_ids
  publicly_accessible    = false
  multi_az               = false

  # Demo settings: easy to tear down. Not for production data.
  skip_final_snapshot = true
  deletion_protection = false
}
