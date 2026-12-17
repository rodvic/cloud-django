variable "region" {
  description = "AWS region. Defaults to AWS_REGION or AWS_DEFAULT_REGION (same priority as the AWS CLI); eu-west-1 if neither is set"
  type        = string
  default     = env("AWS_REGION") != "" ? env("AWS_REGION") : (env("AWS_DEFAULT_REGION") != "" ? env("AWS_DEFAULT_REGION") : "eu-west-1")
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "app_version" {
  type    = string
  default = "1.0.0"
}

locals {
  common_tags = {
    Environment = "example_03"
    Name        = "example_03_django_app"
  }
}
