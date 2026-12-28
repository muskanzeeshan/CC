output "nginx_sg_id" {
  description = "Nginx security group ID"
  value       = aws_security_group.nginx_sg.id
}

output "backend_sg_id" {
  description = "Apache backend security group ID"
  value       = aws_security_group.backend_sg.id
}
