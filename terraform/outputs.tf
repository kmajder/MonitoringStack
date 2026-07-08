output "instance_public_ip" {
  description = "Public IP address of the EC2"
  value       = aws_instance.monitoring.public_ip
}

output "ssh_command" {
  description = "Command to SSH into the instance"
  value       = "ssh -i <path_to_private_key> ubuntu@${aws_instance.monitoring.public_ip}"
}
