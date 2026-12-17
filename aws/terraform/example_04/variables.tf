variable "region" {
  description = "AWS region. If null, the provider uses AWS_REGION or AWS_DEFAULT_REGION. Override with -var or TF_VAR_region"
  type        = string
  default     = null
}

variable "instance_type" {
  description = "EC2 instance type. t3.micro is offered in most regions and zones (t2.micro is not, e.g. eu-north-1)"
  type        = string
  default     = "t3.micro"
}

variable "rds_password" {
  description = "Password for the RDS admin user. Set via environment variable TF_VAR_rds_password"
  type        = string
  sensitive   = true
}

variable "s3_bucket_name" {
  description = "Globally unique name of the S3 bucket. Set via environment variable TF_VAR_s3_bucket_name"
  type        = string
}
