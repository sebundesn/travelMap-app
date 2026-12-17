output "instance_id" {
  value = aws_instance.app.id
}

output "public_ipv4" {
  value = aws_eip.app.public_ip
}

output "ipv6" {
  value = aws_instance.app.ipv6_addresses
}

output "url" {
  value = "https://${var.domain}"
}

output "ssm_session" {
  description = "Shell on the server without SSH."
  value       = "aws ssm start-session --target ${aws_instance.app.id}"
}
