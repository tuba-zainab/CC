variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "availability_zone" {
  description = "Availability Zone for the subnet"
  type        = string
}

variable "ami_id" {
  description = "Amazon Linux 2023 x86-64 AMI ID"
  type        = string
}

variable "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  type        = string
  validation {
    condition     = can(cidrnetmask(var.vpc_cidr_block))
    error_message = "vpc_cidr_block must be a valid IPv4 CIDR."
  }
}

variable "subnet_cidr_block" {
  description = "CIDR block of the public subnet"
  type        = string
  validation {
    condition     = can(cidrnetmask(var.subnet_cidr_block))
    error_message = "subnet_cidr_block must be a valid IPv4 CIDR."
  }
}

variable "env_prefix" {
  description = "Unique prefix for resource names"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "public_key" {
  description = "Path to the SSH public key"
  type        = string
}

variable "backend_servers" {
  description = "Apache backend definitions"
  type = list(object({
    name        = string
    suffix      = string
    script_path = string
  }))
  validation {
    condition = length(var.backend_servers) == 3 && length(setsubtract(
      ["web-1", "web-2", "web-3"], [for s in var.backend_servers : s.name]
    )) == 0
    error_message = "Backends must be named web-1, web-2 and web-3."
  }
}