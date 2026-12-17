# Example 03 - Create Networking Resources and EC2 Instance with modules

This example demonstrates how to create networking resources such as VPC, subnets, internet gateway, and route tables using Terraform modules, along with an SSH key pair and an EC2 instance.

## Infrastructure Diagram

![Infrastructure Diagram](infrastructure.svg)

> The diagram uses `eu-west-1` and its zones as an example. In another region, the resources are created in the first three Availability Zones of that region.

The diagram shows the complete AWS infrastructure including:

- VPC (10.3.0.0/16) with DNS hostnames enabled
- Three subnets across the first three availability zones of the selected region
- Internet Gateway for external connectivity
- Default Route Table with internet route (0.0.0.0/0 → IGW)
- Inbound SSH rule (port 22, open to 0.0.0.0/0) added to the default Security Group of the VPC
- EC2 instance (t3.micro by default) in subnet_01 with public IP enabled
- RSA key pair for SSH authentication. The private key is saved locally as `ec2_key.pem`
- Latest official Ubuntu 24.04 AMI (Canonical) of the selected region, looked up with a `aws_ami` data source and used with the `ubuntu` user. The instance type is the `instance_type` variable (`t3.micro` by default)

## Prerequisites

- Run the Docker container with Terraform built from the aws/terraform directory: [docker build and run instructions](../README.md)
- AWS credentials passed to the container as environment variables (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`). Without them, `plan` and `apply` fail.
- AWS region: Terraform uses the `AWS_DEFAULT_REGION` environment variable that you passed to the container (`export AWS_DEFAULT_REGION=<region>` before starting it, see [AWS Regions](../../README.md#aws-regions)). To use another region only for this example, add `-var region=<region>` to the Terraform commands or set `TF_VAR_region`.
- Costs: with the credit-based Free Tier, the EC2 instance, its public IPv4 address and its EBS volume are charged against your credits (accounts created before the change may follow the previous 12-month model). Check which instance types your plan allows and your remaining credit balance in the console. Run `terraform destroy` when you finish.

```bash
cd example_03
```

## Terraform Initialization

Before running the Terraform commands, ensure you have initialized the Terraform configuration. This step downloads the necessary provider plugins (`aws`, `tls` and `local`).

```bash
terraform init
```

## Terraform Format and Validation

Format the configuration files (including the modules) and check that the configuration is valid:

```bash
terraform fmt -recursive
terraform validate
```

## Terraform Plan

To see what changes Terraform will make to your AWS environment, run the following command. This generates an execution plan without making any changes.

> You can use the `-out` option to save the plan to a file for later execution:

```bash
terraform plan -out=tfplan
```

- Expected summary at the end of the output:

```bash
Plan: 11 to add, 0 to change, 0 to destroy.
```

## Terraform Apply

To apply the changes defined in your Terraform configuration, run the following command. This will create the networking resources, the key pair and the EC2 instance in your AWS account.

> A saved plan is applied without asking for confirmation, because the plan was already reviewed in the previous step.

```bash
terraform apply tfplan
```

- Expected output:

```bash
Apply complete! Resources: 11 added, 0 changed, 0 destroyed.
```

> Terraform stores the private key in plain text in `terraform.tfstate` and in `ec2_key.pem`. Both files are ignored by git. Do not share them or commit them.

## SSH Connection to EC2 Instance

To connect to the EC2 instance created by Terraform, you need to use SSH. A key pair is generated during the Terraform apply process, and the private key is saved in `ec2_key.pem` in this directory.

1. Get the public IP of the instance. The output is a list because the EC2 module uses `count`:

   ```bash
   terraform output -json ec2_instance_public_ip
   ```

   ```bash
   [
     "<EC2_INSTANCE_PUBLIC_IP>"
   ]
   ```

2. Connect with the key and the user of the AMI:

   ```bash
   ssh -i ec2_key.pem ubuntu@<EC2_INSTANCE_PUBLIC_IP>
   ```

> The instance can take a minute to accept connections after `apply`. The first time, SSH asks you to confirm the host fingerprint: type `yes`.
>
> The SSH rule is open to the whole internet (`0.0.0.0/0`). In a real environment, restrict it to your own IP address.

## Terraform Destroy

To clean up and remove all the resources created by Terraform, you can run the destroy command. This will delete all the resources defined in your Terraform configuration, including the local `ec2_key.pem` file.

```bash
terraform destroy
```
