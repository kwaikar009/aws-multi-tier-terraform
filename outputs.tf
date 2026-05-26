# outputs.tf

output "load_balancer_dns" {
  value       = "http://${aws_lb.external_alb.dns_name}"
  description = "The public entrypoint URL to access your multi-tier web application"
}

output "vpc_id" {
  value       = aws_vpc.main.id
  description = "The tracking ID of the newly created custom VPC"
}

output "private_web_server1_ip" {
  value       = aws_instance.web_server1.private_ip
  description = "The internal, private IP address of the web server1 (not accessible via public internet)"
}

output "private_web_server2_ip" {
  value       = aws_instance.web_server2.private_ip
  description = "The internal, private IP address of the web server2 (not accessible via public internet)"
}