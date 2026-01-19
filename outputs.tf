output "instance_public_ip" {
  description = "The public IP address of the EC2 instance"
  value       = module.compute.public_ip
}

output "ssh_connection" {
  description = "SSH connection string to access the EC2 instance"
  value       = "ssh -i .ssh/default.key ubuntu@${module.compute.public_ip}"
}