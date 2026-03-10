output "public_ip" {
  description = "Public IP address of WordPress EC2"
  value       = aws_eip.wordpress_eip.public_ip
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.wordpress_vpc.id
}

output "public_subnet_id" {
  description = "Public subnet for WordPress"
  value       = aws_subnet.app_inet_subnet.id
}

output "private_subnet_a_id" {
  description = "Private subnet A"
  value       = aws_subnet.app_db_subnet_a.id
}

output "private_subnet_b_id" {
  description = "Private subnet B"
  value       = aws_subnet.app_db_subnet_b.id
}
