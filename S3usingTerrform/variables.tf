variable "aws_region" {
  description = "AWS region to create the bucket in"
  type        = string
  default     = "ap-south-1"
}

variable "bucket_name" {
  description = "Globally unique name for the S3 bucket (lowercase, 3-63 chars)"
  type        = string
}

variable "environment" {
  description = "Environment tag, e.g. dev, staging, prod"
  type        = string
  default     = "dev"
}

variable "enable_versioning" {
  description = "Turn on object versioning"
  type        = bool
  default     = true
}
