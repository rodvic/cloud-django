terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.99.1"
    }
  }
  # The backend region is read from AWS_REGION or AWS_DEFAULT_REGION (backends cannot use variables)
  backend "s3" {
    key     = "terraform.tfstate"
    encrypt = true
  }
}

# Configure the AWS Provider
provider "aws" {
  region = var.region
}

# Variable for the AWS region
variable "region" {
  description = "AWS region. If null, the provider uses AWS_REGION or AWS_DEFAULT_REGION. Override with -var or TF_VAR_region"
  type        = string
  default     = null
}

# Availability zones of the selected region
data "aws_availability_zones" "available" {
  state = "available"

  # Exclude Local Zones and Wavelength Zones
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required"]
  }

  lifecycle {
    postcondition {
      condition     = length(self.names) >= 3
      error_message = "This example needs a region with at least 3 Availability Zones. Choose another region with AWS_DEFAULT_REGION or -var region=<region>."
    }
  }
}

# Create a VPC
resource "aws_vpc" "vpc_01" {
  cidr_block           = "10.2.0.0/16"
  enable_dns_hostnames = true

  tags = {
    Environment = "example_02"
    Name        = "example_02_vpc"
  }
}

# Create subnets
resource "aws_subnet" "subnet_01" {
  vpc_id            = aws_vpc.vpc_01.id
  cidr_block        = "10.2.1.0/24"
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Environment = "example_02"
    Name        = "example_02_subnet_01"
  }
}

resource "aws_subnet" "subnet_02" {
  vpc_id            = aws_vpc.vpc_01.id
  cidr_block        = "10.2.2.0/24"
  availability_zone = data.aws_availability_zones.available.names[1]

  tags = {
    Environment = "example_02"
    Name        = "example_02_subnet_02"
  }
}

resource "aws_subnet" "subnet_03" {
  vpc_id            = aws_vpc.vpc_01.id
  cidr_block        = "10.2.3.0/24"
  availability_zone = data.aws_availability_zones.available.names[2]

  tags = {
    Environment = "example_02"
    Name        = "example_02_subnet_03"
  }
}

# Create an internet gateway
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc_01.id

  tags = {
    Environment = "example_02"
    Name        = "example_02_igw"
  }
}

# Create a route to the internet through the internet gateway
resource "aws_route" "route_internet" {
  route_table_id         = aws_vpc.vpc_01.default_route_table_id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

# Create an output with VPC ID
output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.vpc_01.id
}

# Create an output to subnet ID
output "subnet_ids" {
  description = "The IDs of the subnets"
  value = [
    aws_subnet.subnet_01.id,
    aws_subnet.subnet_02.id,
    aws_subnet.subnet_03.id
  ]
}

# Create an output for default security group ID
output "default_security_group_id" {
  description = "The ID of the default security group"
  value       = aws_vpc.vpc_01.default_security_group_id
}
