# Example 04 - Network Segmentation: Public EC2 and Private RDS

This example demonstrates how to create a segmented network architecture with:

- **Public subnet**: EC2 instance with public IP and Internet Gateway access
- **Private subnets**: RDS MySQL database in isolated subnets (multi-AZ ready)
- **Security groups**: Separated security groups for EC2 (public access) and RDS (private access only from EC2)

## Infrastructure Diagram

![Infrastructure Diagram](infrastructure.svg)

> The diagram uses `eu-west-1` and its zones as an example. In another region, the resources are created in the first three Availability Zones of that region.

The diagram shows the complete network segmentation architecture including:

- VPC (10.4.0.0/16) with DNS hostnames enabled
- Internet Gateway with public route table
- 3 Public Subnets (10.4.1-3.0/24) with Internet access for EC2 instances
- 3 Private Subnets (10.4.10-12.0/24) isolated from Internet for RDS database
- EC2 instance (t3.micro by default) with public IP in public subnet running Docker + Nginx
- RDS MySQL 8.4 database (db.t3.micro) in private subnets, multi-AZ ready, not publicly accessible
- MySQL connection from EC2 to RDS (port 3306)
- S3 bucket with versioning enabled and server-side encryption (AES256)
- RSA key pair for SSH authentication. The private key is saved locally as `ec2_key.pem`

## Architecture

### Network Design

- **VPC**: 10.4.0.0/16
- **Public Subnets**:
  - 10.4.1.0/24 (first availability zone of the region)
  - 10.4.2.0/24 (second availability zone)
  - 10.4.3.0/24 (third availability zone)
  - For EC2 instances
- **Private Subnets**:
  - 10.4.10.0/24 (first availability zone of the region)
  - 10.4.11.0/24 (second availability zone)
  - 10.4.12.0/24 (third availability zone)
  - For RDS (multi-AZ subnet group)

### Security

- **EC2 Security Group**: Allows SSH (22) and HTTP (8000, Nginx) from the whole Internet (`0.0.0.0/0`), and all outbound traffic. In a real environment, restrict SSH to your own IP address
- **RDS Security Group**: Allows MySQL (3306) only from EC2 security group
- **RDS**: Not publicly accessible, only reachable from EC2 instances

### Components

1. **VPC** with DNS hostnames enabled
2. **Internet Gateway** attached to VPC
3. **Public Route Table** with route to Internet Gateway
4. **EC2 Instance** in public subnet with public IP, running Docker and Nginx (port 8000) installed by `user_data`
5. **RDS MySQL** in private subnets without public access
6. **Security Groups** for EC2 and RDS
7. **S3 bucket** with versioning and encryption
8. **Key pair** for SSH, generated with the `tls` provider

## Prerequisites

- Run the Docker container with Terraform built from the aws/terraform directory: [docker build and run instructions](../README.md)
- AWS credentials passed to the container as environment variables (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`). Without them, `plan` and `apply` fail.
- AWS region: Terraform uses the `AWS_DEFAULT_REGION` environment variable that you passed to the container (`export AWS_DEFAULT_REGION=<region>` before starting it, see [AWS Regions](../../README.md#aws-regions)). To use another region only for this example, add `-var region=<region>` to the Terraform commands or set `TF_VAR_region`.
- Costs: with the credit-based Free Tier, the EC2 instance, its public IPv4 address, the EBS volume, the RDS instance and its storage are charged against your credits (accounts created before the change may follow the previous 12-month model). Check which instance types and services your plan allows and your remaining credit balance in the console. Run `terraform destroy` when you finish.

```bash
cd example_04
```

## Terraform Initialization

Before running the Terraform commands, ensure you have initialized the Terraform configuration. This step downloads the necessary provider plugins.

```bash
terraform init
```

## Terraform Format and Validation

Format the configuration files (including the modules) and check that the configuration is valid:

```bash
terraform fmt -recursive
terraform validate
```

## Terraform Variables

The configuration requires two variables, set as environment variables:

- `TF_VAR_s3_bucket_name`: S3 bucket names must be globally unique. Therefore, set the bucket name with a timestamp to ensure uniqueness.
- `TF_VAR_rds_password`: password of the RDS `admin` user.

```bash
export TF_VAR_s3_bucket_name="proupsa-bucket-example-04-$(date +%Y%m%d%H%M%S)"
read -s -p "RDS admin password: " TF_VAR_rds_password && export TF_VAR_rds_password
```

> Use a strong password of your own. `read -s` avoids showing it on screen and saving it in the shell history. Terraform stores it in plain text in `terraform.tfstate` and in `tfplan`, both ignored by git. Do not share or commit them.

> Keep the same terminal session until `terraform destroy`. In a new session, Terraform prompts for the missing values, and repeating the `export` of the bucket name generates a different name, so the plan proposes a different bucket.

## Terraform Plan

To see what changes Terraform will make to your AWS environment, run the following command. This generates an execution plan without making any changes.

> You can use the `-out` option to save the plan to a file for later execution:

```bash
terraform plan -out=tfplan
```

- Expected summary at the end of the output:

```bash
Plan: 28 to add, 0 to change, 0 to destroy.
```

## Terraform Apply

To apply the changes defined in your Terraform configuration, run the following command. This will create the networking resources, the EC2 instance, the RDS database, the S3 bucket and the key pair in your AWS account.

> A saved plan is applied without asking for confirmation, because the plan was already reviewed in the previous step. Creating the RDS instance can take several minutes.

```bash
terraform apply tfplan
```

- Expected output:

```bash
Apply complete! Resources: 28 added, 0 changed, 0 destroyed.
```

> Terraform also stores the SSH private key in plain text in `terraform.tfstate` and in `ec2_key.pem`. Both files are ignored by git. Do not share them or commit them.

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

2. Connect with the key and the user of the AMI (`ubuntu`):

   ```bash
   ssh -i ec2_key.pem ubuntu@<EC2_INSTANCE_PUBLIC_IP>
   ```

> The instance can take a minute to accept connections after `apply`. The first time, SSH asks you to confirm the host fingerprint: type `yes`.

## Verify the Nginx Web Server

The `user_data` script installs Docker and starts an Nginx container that publishes port 80 as port 8000. Wait a couple of minutes after `apply` for the script to finish, and then request the page:

```bash
curl http://<EC2_INSTANCE_PUBLIC_IP>:8000
```

The output is the HTML of the Nginx welcome page.

## Verify the Connection from EC2 to RDS

The RDS instance is not publicly accessible: it only accepts connections on port 3306 from the EC2 security group. Get the RDS address from your Terraform session:

```bash
terraform output -raw rds_address
```

Then connect to the EC2 instance by SSH (previous section) and run a MySQL client in a Docker container, using the address obtained above. Docker is already installed on the instance. Enter the RDS password when prompted:

```bash
sudo docker run --rm -it mysql:8.4 mysql -h <RDS_ADDRESS> -u admin -p
```

The same command from your own computer cannot reach the database.

## Terraform Destroy

To clean up and remove all the resources created by Terraform, you can run the destroy command. This will delete all the resources defined in your Terraform configuration, including the local `ec2_key.pem` file.

```bash
terraform destroy
```

> WARNING: The RDS instance is deleted without a final snapshot (`skip_final_snapshot = true`), so its data is lost. The destroy of the S3 bucket fails if the bucket contains objects (`force_destroy = false`). Empty the bucket first, including all object versions. Deleting the RDS instance can take several minutes.
