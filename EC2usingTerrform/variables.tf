variable "aws_region" {
  description = "AWS region to launch the instance in"
  type        = string
  default     = "ap-south-1"
}

variable "instance_name" {
  description = "Name tag for the instance"
  type        = string
  default     = "tiny-ec2"
}

variable "instance_type" {
  description = "EC2 instance type. t4g.nano is the smallest (ARM); use t3.nano or t3.micro for x86"
  type        = string
  default     = "t4g.nano"
}

variable "architecture" {
  description = "AMI architecture: arm64 for t4g.*, x86_64 for t3.* / t2.*"
  type        = string
  default     = "arm64"

  validation {
    condition     = contains(["arm64", "x86_64"], var.architecture)
    error_message = "architecture must be arm64 or x86_64."
  }
}

variable "key_name" {
  description = "Name of an existing EC2 key pair for SSH (null = no key)"
  type        = string
  default     = null
}

variable "allowed_ssh_cidr" {
  description = "IP range allowed to SSH in, e.g. \"203.0.113.10/32\" (your public IP)"
  type        = string
}

variable "environment" {
  description = "Environment tag, e.g. dev, staging, prod"
  type        = string
  default     = "dev"
}
