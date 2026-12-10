output "vpc_id" {
  value = aws_vpc.this.id
}

output "subnet_ids" {
  value = aws_subnet.this[*].id
}

output "route_table_id" {
  value = aws_route_table.this.id
}

output "db_security_group_id" {
  value = aws_security_group.db.id
}
