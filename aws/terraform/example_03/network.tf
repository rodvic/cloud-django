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

module "vpc" {
  source               = "./modules/vpc"
  cidr_block           = "10.3.0.0/16"
  enable_dns_hostnames = true
  tags = {
    Environment = "example_03"
    Name        = "example_03_vpc"
  }
}

module "subnets" {
  source = "./modules/subnet"
  vpc_id = module.vpc.vpc_id
  subnets = {
    subnet_01 = {
      cidr_block = "10.3.1.0/24"
      az         = data.aws_availability_zones.available.names[0]
      tags = {
        Environment = "example_03"
        Name        = "example_03_subnet_01"
      }
    }
    subnet_02 = {
      cidr_block = "10.3.2.0/24"
      az         = data.aws_availability_zones.available.names[1]
      tags = {
        Environment = "example_03"
        Name        = "example_03_subnet_02"
      }
    }
    subnet_03 = {
      cidr_block = "10.3.3.0/24"
      az         = data.aws_availability_zones.available.names[2]
      tags = {
        Environment = "example_03"
        Name        = "example_03_subnet_03"
      }
    }
  }
}

module "igw" {
  source = "./modules/internet_gateway"
  vpc_id = module.vpc.vpc_id
  tags = {
    Environment = "example_03"
    Name        = "example_03_igw"
  }
}

module "route_internet" {
  source                 = "./modules/route"
  route_table_id         = module.vpc.default_route_table_id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = module.igw.igw_id
}

module "allow_ssh" {
  source            = "./modules/security_group_rule"
  security_group_id = module.vpc.default_security_group_id
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "Allow SSH from anywhere"
}
