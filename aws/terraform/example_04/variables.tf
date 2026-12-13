variable "rds_password" {
  description = "Password for the RDS admin user. Set via environment variable TF_VAR_rds_password"
  type        = string
  sensitive   = true
}

variable "s3_bucket_name" {
  description = "Globally unique name of the S3 bucket. Set via environment variable TF_VAR_s3_bucket_name"
  type        = string
}
