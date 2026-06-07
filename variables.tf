variable "bucket_name" {
  description = "Globally unique S3 bucket name for the static site"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "prod"
}
