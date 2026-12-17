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
