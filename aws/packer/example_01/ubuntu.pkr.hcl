packer {
  required_plugins {
    amazon = {
      version = ">= 1.2.8"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

variable "region" {
  description = "AWS region. Defaults to AWS_REGION or AWS_DEFAULT_REGION (same priority as the AWS CLI); eu-west-1 if neither is set"
  type        = string
  default     = env("AWS_REGION") != "" ? env("AWS_REGION") : (env("AWS_DEFAULT_REGION") != "" ? env("AWS_DEFAULT_REGION") : "eu-west-1")
}

source "amazon-ebs" "ubuntu" {
  ami_name      = "example-01-ubuntu"
  instance_type = "t3.micro"
  region        = var.region
  source_ami_filter {
    filters = {
      name                = "ubuntu/images/*ubuntu-noble-24.04-amd64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    most_recent = true
    owners      = ["099720109477"]
  }
  ssh_username = "ubuntu"
  tags = {
    Environment = "example_01"
    Name        = "example_01_ubuntu"
  }
}

build {
  sources = ["source.amazon-ebs.ubuntu"]
}
