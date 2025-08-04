output "public_vpc_id" {
  value = aws_vpc.public_vpc.id
}

output "ssm_jump_host_id" {
  value = aws_instance.ssm_jump_host.id
}

