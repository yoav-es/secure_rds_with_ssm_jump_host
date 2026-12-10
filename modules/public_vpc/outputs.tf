output "vpc_id" {
  value = aws_vpc.this.id
}

output "route_table_id" {
  value = aws_route_table.this.id
}

output "instance_id" {
  value = aws_instance.jump_host.id
}
