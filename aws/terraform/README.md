# Terraform examples for AWS

This directory contains examples of using Terraform to manage AWS resources. It includes a Dockerfile to build an image with Terraform and the AWS CLI installed, allowing you to run Terraform commands in a containerized environment.

> Reference: [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

Use the Amazon Web Services (AWS) provider to interact with the many resources supported by AWS. You must configure the provider with the proper credentials before you can use it.

## Building a Docker Image with Terraform, Packer and AWS CLI

This example demonstrates how to build a Docker image that includes Terraform, Packer and the AWS CLI, which can be used for managing AWS resources.

> From aws/terraform repository path

```bash
docker build --load -t terraform-packer-awscli . -f Dockerfile
```

## Running the Docker Container

Once the Docker image is built, you can run a container from it. This container will have both Terraform and the AWS CLI installed, allowing you to manage AWS resources using Terraform.

> Mount full repository to /workspace in container `$(pwd)/../..` and set working directory to `/workspace/aws/terraform`.
>
> Use your AWS credentials as environment variables to authenticate with AWS.

```bash
docker run -it --rm \
  -e AWS_ACCESS_KEY_ID=${AWS_ACCESS_KEY_ID} \
  -e AWS_SECRET_ACCESS_KEY=${AWS_SECRET_ACCESS_KEY} \
  -e AWS_DEFAULT_REGION=${AWS_DEFAULT_REGION} \
  -v $(pwd)/../..:/workspace \
  -w /workspace/aws/terraform \
  terraform-packer-awscli \
  /bin/bash
```

## AWS Region

All examples use the region defined in the `AWS_DEFAULT_REGION` environment variable. Set it on your computer before starting the container (the `docker run` command above passes it in), for example:

```bash
export AWS_DEFAULT_REGION=eu-north-1
```

> Some accounts or organizations only allow certain regions (for example, with a service control policy). If you get `AccessDenied` or `explicit deny in a service control policy`, try another region. The examples create three subnets, so the region must have at least three standard Availability Zones (Local Zones are excluded). The availability zones and the Ubuntu AMI are looked up automatically for the selected region, and the EC2 type is `t3.micro` because `t2.micro` is not available in every region (for example `eu-north-1`). `t3.micro` is offered in most regions and zones, but not in every one; if the apply reports that the type is not supported in an Availability Zone, set `-var instance_type=<type>`.
>
> To override the region for a single example, pass `-var region=<region>` to `terraform plan` and `terraform apply`, or set `TF_VAR_region`.

## Examples

This directory contains various examples of using Terraform with AWS. Each example is in its own subdirectory, and you can run the Terraform commands within each subdirectory to manage the respective AWS resources.

- [example_01](./example_01/README.md): Create an S3 Bucket
- [example_02](./example_02/README.md): Create Networking Resources with main.tf
- [example_03](./example_03/README.md): Create Networking Resources and EC2 Instance with modules
- [example_04](./example_04/README.md): Network Segmentation: Public EC2 and Private RDS
