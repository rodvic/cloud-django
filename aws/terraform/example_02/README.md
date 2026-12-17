# Example 02 - Create Networking Resources with main.tf

This example demonstrates how to create networking resources such as VPC, subnets, internet gateway, and a default route to the internet using Terraform.

## Infrastructure Diagram

![Infrastructure Diagram](infrastructure.svg)

> The diagram uses `eu-west-1` and its zones as an example. In another region, the resources are created in the first three Availability Zones of that region.

The diagram shows the complete AWS infrastructure including:

- VPC (10.2.0.0/16) with DNS hostnames enabled
- Three subnets across the first three availability zones of the selected region
- Internet Gateway for external connectivity
- Default Route Table with internet route (0.0.0.0/0 → IGW)
- S3 bucket for Terraform state storage

## Prerequisites

- Run the Docker container with Terraform built from the aws/terraform directory: [docker build and run instructions](../README.md)
- AWS credentials passed to the container as environment variables (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`). Without them, the AWS CLI and Terraform commands fail.
- AWS region: Terraform uses the `AWS_DEFAULT_REGION` environment variable that you passed to the container (`export AWS_DEFAULT_REGION=<region>` before starting it, see [AWS Regions](../../README.md#aws-regions)). To use another region only for this example, add `-var region=<region>` to the Terraform commands or set `TF_VAR_region`.

```bash
cd example_02
```

## Generate Bucket for Terraform State

To manage the Terraform state file, you need to create an S3 bucket. This bucket will store the state file and allow for remote state management.

> S3 bucket names must be globally unique. Therefore, we set the bucket name using an environment variable with a timestamp to ensure uniqueness.

```bash
export S3_BUCKET_NAME="proupsa-example-02-$(date +%Y%m%d%H%M%S)"
aws s3api create-bucket --bucket ${S3_BUCKET_NAME} --region ${AWS_DEFAULT_REGION} --create-bucket-configuration LocationConstraint=${AWS_DEFAULT_REGION}
```

> In `us-east-1`, remove the `--create-bucket-configuration` option: that region does not accept a `LocationConstraint`.
>
> The Terraform S3 backend also reads the region from `AWS_DEFAULT_REGION`, so the state bucket and the resources can be in the same region.

> Keep the same terminal session (or re-export `S3_BUCKET_NAME` with the same value) until the end of the example. It is required by `terraform init` and by the final bucket deletion.

- Optional: enable versioning on the state bucket to recover previous state versions:

```bash
aws s3api put-bucket-versioning --bucket ${S3_BUCKET_NAME} --versioning-configuration Status=Enabled
```

> With versioning enabled, the final bucket deletion requires removing all object versions and delete markers (see the last section).

## Terraform Initialization

Before running the Terraform commands, ensure you have initialized the Terraform configuration. This step downloads the necessary provider plugins.

```bash
terraform init -backend-config="bucket=${S3_BUCKET_NAME}"
```

## Terraform Plan

To see what changes Terraform will make to your AWS environment, run the following command. This generates an execution plan without making any changes.

> You can use the `-out` option to save the plan to a file for later execution:

```bash
terraform plan -out=tfplan
```

- Expected summary at the end of the output:

```bash
Plan: 6 to add, 0 to change, 0 to destroy.
```

## Terraform Apply with target (optional)

If you want to apply changes only to specific resources, you can use the `-target` option. For example, to apply changes only to the VPC resource, run:

```bash
terraform apply -target=aws_vpc.vpc_01
```

> WARNING: Using `-target` can lead to an incomplete state if not used carefully. It is recommended to use it only when necessary. After applying the target, the saved `tfplan` becomes stale (`Saved plan is stale`), so generate a new plan with `terraform plan -out=tfplan` before the full apply.

## Terraform Apply

To apply the changes defined in your Terraform configuration, run the following command. This will create the networking resources in your AWS account.

> A saved plan is applied without asking for confirmation, because the plan was already reviewed in the previous step.

```bash
terraform apply tfplan
```

- Expected output:

```bash
Apply complete! Resources: 6 added, 0 changed, 0 destroyed.
```

## Terraform Refresh

To refresh the Terraform state with the latest information from your AWS environment, run the following command. This updates the state file with the current state of resources after showing the detected changes and asking for confirmation.

```bash
terraform apply -refresh-only
```

> The `terraform refresh` command is deprecated because it modifies the state without confirmation. To only see the detected changes without modifying the state, use `terraform plan -refresh-only`.

## Terraform Output

After applying the configuration, you can view the output variables defined in your Terraform configuration. This will display the VPC ID, the subnet IDs and the default security group ID.

```bash
terraform output
```

## Terraform State rm

If you need to remove a specific resource from the Terraform state without deleting it from AWS, you can use the `terraform state rm` command. For example, to remove the VPC resource from the state, first save its ID (it is needed to import it again later) and then remove it:

```bash
export VPC_ID=$(terraform output -raw vpc_id)
terraform state rm aws_vpc.vpc_01
```

> This command will not delete the resource from AWS; it will only remove it from Terraform's management. While the VPC is out of the state, `terraform destroy` will not delete it. Import it again (next section) before destroying, or it will remain in AWS.

## Terraform Import

If you have existing resources that you want to manage with Terraform, you can import them into your Terraform state. The resource must be defined in the configuration and must not already be in the state, otherwise Terraform returns `Resource already managed by Terraform`.

For example, to import again the VPC removed from the state in the previous section. If you lost the `VPC_ID` variable, find the ID in the AWS console or with `aws ec2 describe-vpcs`.

1. Import the VPC into the state:

   ```bash
   terraform import aws_vpc.vpc_01 ${VPC_ID}
   ```

2. Check that there are no differences between the configuration and the imported resource:

   ```bash
   terraform plan
   ```

## Terraform Destroy

To remove all the resources created by this Terraform configuration, you can run the following command. This will delete the VPC, subnets, internet gateway, and the internet route. The default route table is deleted together with the VPC.

> After running this command, Terraform will prompt you to confirm the destruction of resources. Type `yes` to proceed.

```bash
terraform destroy
```

## Delete S3 bucket

After destroying the Terraform-managed resources, you may want to delete the S3 bucket used for storing the Terraform state. Before deleting the bucket, ensure it is empty, including all object versions and delete markers.

> If versioning is enabled, `aws s3 rm --recursive` is not enough: it only adds a delete marker and keeps the previous versions, and `delete-bucket` fails with `BucketNotEmpty`. The following loop deletes every version and delete marker, so it also works when versioning is not enabled.

```bash
# Delete all object versions and delete markers
aws s3api list-object-versions --bucket ${S3_BUCKET_NAME} \
  --query '[Versions,DeleteMarkers][][].[Key,VersionId]' --output text |
while IFS=$'\t' read -r key version_id; do
  aws s3api delete-object --bucket ${S3_BUCKET_NAME} --key "${key}" --version-id "${version_id}"
done

# Delete bucket
aws s3api delete-bucket --bucket ${S3_BUCKET_NAME}
```
