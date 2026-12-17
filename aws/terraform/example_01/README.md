# Example 01 - Create an S3 Bucket

This example demonstrates how to create an S3 bucket using Terraform.

> Reference: [Terraform AWS S3 Bucket](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket)

## Prerequisites

- Run the Docker container with Terraform built from the aws/terraform directory: [docker build and run instructions](../README.md)
- AWS credentials passed to the container as environment variables (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`). Without them, `plan` and `apply` fail.
- AWS region: Terraform uses the `AWS_DEFAULT_REGION` environment variable that you passed to the container (`export AWS_DEFAULT_REGION=<region>` before starting it, see [AWS Regions](../../README.md#aws-regions)). To use another region only for this example, add `-var region=<region>` to the Terraform commands or set `TF_VAR_region`.

```bash
cd example_01
```

## Terraform Initialization

Before running the Terraform commands, ensure you have initialized the Terraform configuration. This step downloads the necessary provider plugins.

```bash
terraform init
```

## Terraform Format

To format the Terraform configuration files, run the following command. This ensures that the code is properly formatted according to Terraform's style conventions.

```bash
terraform fmt
```

## Terraform Validation

To validate the Terraform configuration, run the following command. This checks for syntax errors and ensures that the configuration is valid.

```bash
terraform validate
```

- Output:

```bash
Success! The configuration is valid.
```

### Validation Warnings

If there are any errors or warnings in the configuration, the output will indicate what needs to be fixed. The following example is hypothetical: it is not the content of `main.tf`, and it only shows how a deprecation warning looks.

- aws_s3_bucket section with a deprecated argument:

```hcl
resource "aws_s3_bucket" "example_01" {
  bucket = "proupsa-example-01"
  acl    = "private"
}
```

- Output with validation warnings:

```bash
╷
│ Warning: Argument is deprecated
│
│   with aws_s3_bucket.example_01,
│   on main.tf line 16, in resource "aws_s3_bucket" "example_01":
│   16:   acl    = "private"
│
│ acl is deprecated. Use the aws_s3_bucket_acl resource instead.
╵
Success! The configuration is valid, but there were some validation warnings as shown above.
```

## Bucket Name Variable

S3 bucket names must be globally unique. Therefore, set the bucket name using an environment variable with a timestamp.

```bash
export TF_VAR_s3_bucket_name="proupsa-example-01-$(date +%Y%m%d%H%M%S)"
```

> Keep the same terminal session until `terraform destroy`. If you open a new session, Terraform prompts for the value. If you repeat the `export`, the timestamp changes and the plan proposes a different bucket. To reuse the original name, take it from `terraform output s3_bucket_name`.

## Terraform Plan

To see what changes Terraform will make to your AWS environment, run the following command. This generates an execution plan without making any changes.

```bash
terraform plan
```

- Expected summary at the end of the output:

```bash
Plan: 1 to add, 0 to change, 0 to destroy.
```

## Terraform Apply

To apply the changes and create the S3 bucket, run the following command. This will prompt for confirmation before proceeding.

```bash
terraform apply
```

- You can also apply without prompting for confirmation by using the `-auto-approve` flag:

```bash
terraform apply -auto-approve
```

- Expected output:

```bash
Apply complete! Resources: 1 added, 0 changed, 0 destroyed.

Outputs:

s3_bucket_name = "proupsa-example-01-<timestamp>"
```

- Verify that the bucket exists:

```bash
aws s3 ls | grep proupsa-example-01
```

## Terraform State

Terraform stores the state locally in `terraform.tfstate`, which is ignored by git. Do not delete this file before running `terraform destroy`: Terraform would lose track of the bucket and could not remove it.

To view the current state of the resources managed by Terraform, you can use the following command. This will show you the resources that have been created and their current status.

```bash
terraform state list
```

To view detailed information about a specific resource, you can use:

```bash
terraform state show aws_s3_bucket.bucket_01
```

## Terraform Destroy

To remove the S3 bucket and any resources created by this configuration, run the following command. This will prompt for confirmation before proceeding.

```bash
terraform destroy
```
