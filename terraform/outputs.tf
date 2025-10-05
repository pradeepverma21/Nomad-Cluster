output "nomad_server_public_ip" {
  description = "Public IP address of the Nomad server"
  value       = aws_instance.nomad_server.public_ip
}

output "nomad_server_private_ip" {
  description = "Private IP address of the Nomad server"
  value       = aws_instance.nomad_server.private_ip
}

output "nomad_client_public_ips" {
  description = "Public IP addresses of Nomad clients"
  value       = aws_instance.nomad_client[*].public_ip
}

output "nomad_client_private_ips" {
  description = "Private IP addresses of Nomad clients"
  value       = aws_instance.nomad_client[*].private_ip
}

output "nomad_ui_url" {
  description = "URL to access Nomad UI"
  value       = "http://${aws_instance.nomad_server.public_ip}:4646"
}

output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "ssh_command_server" {
  description = "SSH command to connect to Nomad server"
  value       = "ssh -i scripts/nomad-key ubuntu@${aws_instance.nomad_server.public_ip}"
}

output "ssh_command_clients" {
  description = "SSH commands to connect to Nomad clients"
  value       = [for ip in aws_instance.nomad_client[*].public_ip : "ssh -i scripts/nomad-key ubuntu@${ip}"]
}