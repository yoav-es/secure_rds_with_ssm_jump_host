output "jump_host_id" {
  description = "Instance ID of the jump host"
  value       = module.public_vpc.instance_id
}

output "db_endpoint" {
  description = "Hostname of the database (only resolvable and reachable from inside AWS)"
  value       = module.rds.address
}

output "db_secret_arn" {
  description = "Secrets Manager secret that holds the database master password"
  value       = module.rds.master_user_secret_arn
}

output "connect_command" {
  description = "Open a shell on the jump host"
  value       = "aws ssm start-session --region ${var.region} --target ${module.public_vpc.instance_id}"
}

output "port_forward_command" {
  description = "Forward localhost:5432 to the database through the jump host"
  value       = "aws ssm start-session --region ${var.region} --target ${module.public_vpc.instance_id} --document-name AWS-StartPortForwardingSessionToRemoteHost --parameters host=${module.rds.address},portNumber=5432,localPortNumber=5432"
}
