output "website_url" {
  description = "Public URL of the Hello Deutsche Telekom demo."
  value       = "http://${aws_instance.demo.public_ip}:30080"
}

output "instance_id" {
  description = "EC2 instance ID for connecting through AWS Systems Manager."
  value       = aws_instance.demo.id
}

output "aws_region" {
  description = "Region containing the demo resources."
  value       = var.aws_region
}

output "public_ip" {
  description = "Public IPv4 address of the demo instance."
  value       = aws_instance.demo.public_ip
}
