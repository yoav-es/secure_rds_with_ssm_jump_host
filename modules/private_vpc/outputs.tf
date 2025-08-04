output "private_base_sg_id" {
  description = "Security Group ID for private resources"
  value       = aws_security_group.private_base_sg.id
}

output "private_vpc_id" {
  value = aws_vpc.private_vpc.id
}

output "private_subnet_ids" {
  value = [for subnet in aws_subnet.private_subnets : subnet.id]
}
