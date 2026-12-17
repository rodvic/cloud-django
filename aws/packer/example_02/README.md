# Example 02 - Ubuntu with Docker Image on AWS

This example demonstrates how to create a custom Ubuntu-based AMI with an Nginx Docker container on AWS using Packer.

> Reference: [Provision](https://developer.hashicorp.com/packer/tutorials/aws-get-started/aws-get-started-provision)

## Prerequisites

- Run the Docker container with Terraform, Packer and AWS CLI built from the aws/packer directory: [docker build and run instructions](../README.md)
- AWS credentials passed to the container as environment variables (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`). Without them, `packer build` fails.
- The AWS region is taken from `AWS_REGION` or `AWS_DEFAULT_REGION`, which the container receives from your shell: run `export AWS_DEFAULT_REGION=<region>` before starting it (see [AWS Regions](../../README.md#aws-regions)). If neither is set, the template uses `eu-west-1`. You can also override it with `-var region=<region>`.
- Costs: Packer launches a temporary `t3.micro` EC2 instance (`t2.micro` is not available in every region, for example `eu-north-1`) during the build (a few minutes), and the resulting AMI keeps an EBS snapshot that is charged until you delete it. With the credit-based Free Tier, both are charged against your credits (accounts created before the change may follow the previous 12-month model). Check your plan and your remaining credit balance in the console, and follow the cleanup section when you finish.

```bash
cd example_02
```

## Add provisioner to template

Using provisioners allows you to completely automate modifications to your image after it is created. In this example, we will use the shell provisioner to install Docker on the Ubuntu image, start the Docker service, and run a nginx Docker container.

```hcl
build {
  sources = ["source.amazon-ebs.ubuntu"]

  provisioner "shell" {
    inline = [
      "sudo apt-get update",
      "sudo apt-get install -y docker.io",
      "sudo systemctl enable docker",
      "sudo systemctl start docker",
      "sudo docker run -d --restart always --name nginx -p 8000:80 nginx"
    ]
  }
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

Build the image with the packer build command. Packer launches a temporary instance, runs the provisioner and creates the AMI.

```bash
packer build .
```

## Retrieving the AMI ID

- Get the AMI ID created by Packer. Keep the same terminal session until the cleanup, or run the command again:

```bash
EXAMPLE_02_AMI_ID=$(aws ec2 describe-images --owners self --filters "Name=name,Values=example-02-ubuntu-docker" --query 'Images | sort_by(@, &CreationDate)[-1].ImageId' --output text)
```

## Using the AMI from Terraform (terraform/example_03)

After successfully creating the AMI with Packer, you can use the AMI ID in your Terraform configurations to launch EC2 instances with the custom image. Show the AMI ID to copy it:

```bash
echo ${EXAMPLE_02_AMI_ID}
```

- [Change AMI ID in ec2.tf file - terraform/example_03](../../terraform/example_03/ec2.tf): in the `module "ec2"` block, replace `ami = data.aws_ami.ubuntu.id` (the Ubuntu base image) with the ID of your Packer-built AMI

```hcl
module "ec2" {
  source                        = "./modules/ec2_instance"
  ami                           = "ami-03fd334507439f4d1" # Replaces data.aws_ami.ubuntu.id with your Packer-built AMI ID

  # ...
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

- After the EC2 instance is running, get its public IP (the output is a list) and access the Nginx web server by navigating to `http://<EC2_INSTANCE_PUBLIC_IP>:8000` in your web browser:

```bash
terraform output -json ec2_instance_public_ip
```

- Terraform Destroy

```bash
terraform destroy

# Return to the previous directory (packer/example_02)
popd
```

## Cleanup AMI and Snapshot

Run `terraform destroy` first, so no instance uses the AMI. Then deregister the AMI and delete its snapshot:

```bash
aws ec2 deregister-image --delete-associated-snapshots --image-id ${EXAMPLE_02_AMI_ID}
```
