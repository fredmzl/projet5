output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main_vpc.id
}

output "public_subnet_id_0" {
  description = "The ID of the public subnet"
  value       = aws_subnet.public[0].id
}

output "public_subnet_id_1" {
  description = "The ID of the public subnet"
  value       = aws_subnet.public[1].id
}

