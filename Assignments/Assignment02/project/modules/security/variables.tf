variable "vpc_id" {
  description = "VPC ID for the security groups"
  type        = string
}

variable "env_prefix" {
  description = "Environment prefix for security group names"
  type        = string
}

variable "my_ip" {
  description = "Public IPv4 address of the Codespace with /32"
  type        = string
}
