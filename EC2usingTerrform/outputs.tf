output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.this.id
}

output "public_ip" {
  description = "Public IP address"
  value       = aws_instance.this.public_ip
}

output "ssh_command" {
  description = "Command to SSH in (needs key_name set)"
  value       = var.key_name == null ? "No key pair set" : "ssh -i ${var.key_name}.pem ec2-user@${aws_instance.this.public_ip}"
}
