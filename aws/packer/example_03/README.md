# Example 03 - Ubuntu with Django Docker Image on AWS

This example demonstrates how to create a custom Ubuntu-based AMI with a Django Docker image on AWS using Packer.

> Reference: [Variables](https://developer.hashicorp.com/packer/tutorials/aws-get-started/aws-get-started-variables)

## Prerequisites

- Run the Docker container with Terraform, Packer and AWS CLI built from the aws/packer directory: [docker build and run instructions](../README.md)
- AWS credentials passed to the container as environment variables (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`). Without them, `packer build` fails.
- The AWS region is taken from `AWS_REGION` or `AWS_DEFAULT_REGION`, which the container receives from your shell: run `export AWS_DEFAULT_REGION=<region>` before starting it (see [AWS Regions](../../README.md#aws-regions)). If neither is set, the template uses `eu-west-1`. You can also override it with `-var region=<region>`.
- Costs: Packer launches a temporary `t3.micro` EC2 instance (`t2.micro` is not available in every region, for example `eu-north-1`) during the build (a few minutes), and the resulting AMI keeps an EBS snapshot that is charged until you delete it. With the credit-based Free Tier, both are charged against your credits (accounts created before the change may follow the previous 12-month model). Check your plan and your remaining credit balance in the console, and follow the cleanup section when you finish.

```bash
cd example_03
```

## Add variable to template

In this example, we will add a variable to specify `region` and `instance_type` of instance to be used for building the AMI, as well as a variable for the Django Docker image tag `app_version`.

```hcl
variable "region" {
  description = "AWS region. Defaults to AWS_REGION or AWS_DEFAULT_REGION (same priority as the AWS CLI); eu-west-1 if neither is set"
  type        = string
  default     = env("AWS_REGION") != "" ? env("AWS_REGION") : (env("AWS_DEFAULT_REGION") != "" ? env("AWS_DEFAULT_REGION") : "eu-west-1")
}

# ...
```

## Add local to template

In this example, we will add a local to specify `common_tags` to be used for tagging the AMI.

```hcl
locals {
  common_tags = {
    Environment = "example_03"
    Name        = "example_03_django_app"
  }
}
```

## Add data source to template

In this example, we will add a data source to fetch the latest Ubuntu 24.04 AMI ID.

```hcl
data "amazon-ami" "ubuntu" {
  filters = {
    name                = "ubuntu/images/*ubuntu-noble-24.04-amd64-server-*"
    root-device-type    = "ebs"
    virtualization-type = "hvm"
  }
  most_recent = true
  owners      = ["099720109477"]
}
```

## Using django demo app from repository

In this example, we will clone a [django demo app located in this repository](../../../django/README.md) and build as Docker image using the specified `app_version` tag.

- Copy django app to the instance

```hcl
  provisioner "file" {
    source      = "../../../django"
    destination = "/tmp/django-app"
  }
```

- Install docker service and build docker image with setup-django script

```hcl
  provisioner "shell" {
    script = "scripts/setup-django.sh"
    environment_vars = [
      "APP_VERSION=${var.app_version}"
    ]
  }
```

## Packer Initialization

Before running the Packer commands, ensure you have initialized the Packer configuration. This step downloads the necessary plugins.

```bash
packer init .
```

## Packer Formatting

Format your template. Packer will print out the names of the files it modified, if any. In this case, your template file was already formatted correctly, so Packer won't return any file names.

```bash
packer fmt .
```

## Packer Validation

Validate your template. If Packer detects any invalid configuration, Packer will print out the file name, the error type and line number of the invalid configuration. The template is valid, so Packer will return nothing.

```bash
packer validate .
```

## Building the AMI

Build the image with the packer build command. Packer launches a temporary instance, copies the Django app, builds the Docker image and creates the AMI.

> The AMI name includes `app_version` (`example-03-django-app-<app_version>`). AWS does not allow two AMIs with the same name, so building again with the same version fails. Use a new `app_version`, or deregister the previous AMI first (see the cleanup section). Alternatively, set `force_deregister = true` in the `source` block to replace it automatically.

### Using default variable values

```bash
packer build .
```

### Passing variables via command line

You can override the default variable values using the `-var` flag:

```bash
packer build -var 'region=eu-north-1' -var 'instance_type=t3.micro' -var 'app_version=1.0.0' .
```

### Passing variables via variable file

Create a variable file (e.g., `prod.pkrvars.hcl`):

```hcl
region        = "eu-north-1"
instance_type = "t3.micro"
app_version   = "1.0.0"
```

Then build with the variable file:

```bash
packer build -var-file="prod.pkrvars.hcl" .
```

### Passing variables via environment variables

You can also set variables using environment variables with the `PKR_VAR_` prefix:

```bash
export PKR_VAR_region="eu-north-1"
export PKR_VAR_instance_type="t3.micro"
export PKR_VAR_app_version="1.0.0"
packer build .
```

> The variable file `prod.pkrvars.hcl` is only an example. Do not commit variable files that contain sensitive values: add `*.pkrvars.hcl` to `.gitignore`.

## Retrieving the AMI ID

- Get the AMI ID created by Packer. Keep the same terminal session until the cleanup, or run the command again:

```bash
EXAMPLE_03_AMI_ID=$(aws ec2 describe-images --owners self --filters "Name=name,Values=example-03-django-app-*" --query 'Images | sort_by(@, &CreationDate)[-1].ImageId' --output text)
```

## Using the AMI from Terraform (terraform/example_03)

After successfully creating the AMI with Packer, you can use the AMI ID in your Terraform configurations to launch EC2 instances with the custom image. Show the AMI ID to copy it:

```bash
echo ${EXAMPLE_03_AMI_ID}
```

- [Change AMI ID in ec2.tf file - terraform/example_03](../../terraform/example_03/ec2.tf): in the `module "ec2"` block, replace `ami = data.aws_ami.ubuntu.id` (the Ubuntu base image) with the ID of your Packer-built AMI

```hcl
module "ec2" {
  source                        = "./modules/ec2_instance"
  ami                           = "ami-03fd334507439f4d1" # Replaces data.aws_ami.ubuntu.id with your Packer-built AMI ID

  # ...
}
```

> Pasting the AMI ID works for this example, but it is a hardcoded value that changes with every build. A better practice is to look the AMI up by name with a `data "aws_ami"` source, as the Terraform examples already do for the Ubuntu base image. Use `owners = ["self"]` so that only AMIs from your own account match:
>
> ```hcl
> data "aws_ami" "django_app" {
>   most_recent = true
>   owners      = ["self"]
>
>   filter {
>     name   = "name"
>     values = ["example-03-django-app-*"]
>   }
> }
>
> module "ec2" {
>   # ...
>   ami = data.aws_ami.django_app.id
> }
> ```
>
> Remember that the image tag in `user_data` must still match the `app_version` of the AMI that the lookup returns.

- Add user data to start the Django app container on instance boot in the `module "ec2"` block of the [ec2.tf](../../terraform/example_03/ec2.tf) file in terraform/example_03. The image tag must match the `app_version` used to build the AMI:

```hcl
module "ec2" {
  # ...

  user_data = <<-EOF
    #!/bin/bash
    # use build docker image from packer - cloud-django:APP_VERSION
    docker run -d --restart always -p 8000:8000 cloud-django:1.0.0
  EOF
}
```

- Allow HTTP on port 8000 from anywhere: add this security group rule at the end of the [network.tf](../../terraform/example_03/network.tf) file in terraform/example_03

```hcl
# Allow traffic to port 8000
module "allow_8000" {
  source            = "./modules/security_group_rule"
  security_group_id = module.vpc.default_security_group_id
  from_port         = 8000
  to_port           = 8000
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  description       = "Allow HTTP on port 8000 from anywhere"
}
```

- Terraform Apply (the Terraform example also needs the AWS credentials of the container, see its [README](../../terraform/example_03/README.md))

```bash
# Navigate to the terraform/example_03 directory
pushd ../../terraform/example_03

# Initialize and apply the Terraform configuration
terraform init
terraform apply
```

- After the EC2 instance is running, get its public IP (the output is a list) and access the Django app by navigating to `http://<EC2_INSTANCE_PUBLIC_IP>:8000` in your web browser:

```bash
terraform output -json ec2_instance_public_ip
```

- Terraform Destroy

```bash
terraform destroy

# Return to the previous directory (packer/example_03)
popd
```

## Cleanup AMI and Snapshot

Run `terraform destroy` first, so no instance uses the AMI. Then deregister the AMI and delete its snapshot:

```bash
aws ec2 deregister-image --delete-associated-snapshots --image-id ${EXAMPLE_03_AMI_ID}
```
