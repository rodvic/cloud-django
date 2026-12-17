# Example 01 - build an AWS Ubuntu AMI

This example demonstrates how to build an AWS Ubuntu AMI using Packer.

> Reference: [Build an image](https://developer.hashicorp.com/packer/tutorials/aws-get-started/aws-get-started-build-image)

## Prerequisites

- Run the Docker container with Terraform, Packer and AWS CLI built from the aws/packer directory: [docker build and run instructions](../README.md)
- AWS credentials passed to the container as environment variables (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`). Without them, `packer build` fails.
- The AWS region is taken from `AWS_REGION` or `AWS_DEFAULT_REGION`, which the container receives from your shell: run `export AWS_DEFAULT_REGION=<region>` before starting it (see [AWS Regions](../../README.md#aws-regions)). If neither is set, the template uses `eu-west-1`. You can also override it with `-var region=<region>`.
- Costs: Packer launches a temporary `t3.micro` EC2 instance (`t2.micro` is not available in every region, for example `eu-north-1`) during the build (about 3 minutes in this example), and the resulting AMI keeps an EBS snapshot that is charged until you delete it. With the credit-based Free Tier, both are charged against your credits (accounts created before the change may follow the previous 12-month model). Check your plan and your remaining credit balance in the console, and follow the cleanup section when you finish.

```bash
cd example_01
```

## Packer template

A Packer template is a configuration file that defines the image you want to build and how to build it. Packer templates use the Hashicorp Configuration Language (HCL). This is the template of the example ([ubuntu.pkr.hcl](ubuntu.pkr.hcl)):

```hcl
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
```

- The `packer` block contains Packer settings, including specifying a required Packer version.

- The `source` block configures a specific builder plugin, which is then invoked by a build block. Source blocks use builders and communicators to define what kind of virtualization to use, how to launch the image you want to provision, and how to connect to it.

- The `build` block defines what Packer should do with the EC2 instance after it launches.

> The `source_ami_filter` selects the latest official Ubuntu 24.04 image (owner `099720109477` is Canonical). The AMI is created in the region of the `region` variable (`AWS_DEFAULT_REGION` by default). The sample outputs in this README were produced in `eu-west-1`.

## Packer Initialization

Before running the Packer commands, ensure you have initialized the Packer configuration. This step downloads the necessary plugins.

```bash
packer init .
```

- Example output if not previously initialized:

```bash
Installed plugin github.com/hashicorp/amazon v1.3.9 in "/root/.config/packer/plugins/github.com/hashicorp/amazon/packer-plugin-amazon_v1.3.9_x5.0_linux_amd64"
```

- List installed plugins:

```bash
packer plugins installed
```

- Example output:

```bash
/root/.config/packer/plugins/github.com/hashicorp/amazon/packer-plugin-amazon_v1.3.9_x5.0_linux_amd64
```

## Packer Formatting

Format your template. Packer will print out the names of the files it modified, if any. In this case, your template file was already formatted correctly, so Packer won't return any file names.

```bash
packer fmt .
```

## Packer Validation

Validate your template. If Packer detects any invalid configuration, Packer will print out the file name, the error type and line number of the invalid configuration. The template above is valid, so Packer will return nothing.

```bash
packer validate .
```

- Output:

```bash
The configuration is valid.
```

## Building the AMI

Build the image with the packer build command. Packer will print output similar to what is shown below.

```bash
packer build .
```

> Packer creates a temporary key pair and a temporary security group that allows SSH (port 22) from `0.0.0.0/0` while the build runs, and deletes both at the end. To restrict it, set `temporary_security_group_source_cidrs` in the `source` block.

- Example output (identifiers and IP addresses are synthetic):

```bash
amazon-ebs.ubuntu: output will be in this color.

==> amazon-ebs.ubuntu: Prevalidating any provided VPC information
==> amazon-ebs.ubuntu: Prevalidating AMI Name: example-01-ubuntu
    amazon-ebs.ubuntu: Found Image ID: ami-0123456789abcdef1
==> amazon-ebs.ubuntu: Creating temporary keypair: packer_<id>
==> amazon-ebs.ubuntu: Creating temporary security group for this instance: packer_<id>
==> amazon-ebs.ubuntu: Authorizing access to port 22 from [0.0.0.0/0] in the temporary security groups...
==> amazon-ebs.ubuntu: Launching a source AWS instance...
    amazon-ebs.ubuntu: Instance ID: i-0123456789abcdef0
==> amazon-ebs.ubuntu: Waiting for instance (i-0123456789abcdef0) to become ready...
==> amazon-ebs.ubuntu: Using SSH communicator to connect: 203.0.113.10
==> amazon-ebs.ubuntu: Waiting for SSH to become available...
==> amazon-ebs.ubuntu: Connected to SSH!
==> amazon-ebs.ubuntu: Stopping the source instance...
    amazon-ebs.ubuntu: Stopping instance
==> amazon-ebs.ubuntu: Waiting for the instance to stop...
==> amazon-ebs.ubuntu: Creating AMI example-01-ubuntu from instance i-0123456789abcdef0
==> amazon-ebs.ubuntu: Attaching run tags to AMI...
    amazon-ebs.ubuntu: AMI: ami-0123456789abcdef2
==> amazon-ebs.ubuntu: Waiting for AMI to become ready...
==> amazon-ebs.ubuntu: Skipping Enable AMI deprecation...
==> amazon-ebs.ubuntu: Skipping Enable AMI deregistration protection...
==> amazon-ebs.ubuntu: Adding tags to AMI (ami-0123456789abcdef2)...
==> amazon-ebs.ubuntu: Tagging snapshot: snap-0123456789abcdef0
==> amazon-ebs.ubuntu: Creating AMI tags
    amazon-ebs.ubuntu: Adding tag: "Environment": "example_01"
    amazon-ebs.ubuntu: Adding tag: "Name": "example_01_ubuntu"
==> amazon-ebs.ubuntu: Creating snapshot tags
==> amazon-ebs.ubuntu: Terminating the source AWS instance...
==> amazon-ebs.ubuntu: Cleaning up any extra volumes...
==> amazon-ebs.ubuntu: No volumes to clean up, skipping
==> amazon-ebs.ubuntu: Deleting temporary security group...
==> amazon-ebs.ubuntu: Deleting temporary keypair...
Build 'amazon-ebs.ubuntu' finished after 2 minutes 32 seconds.

==> Wait completed after 2 minutes 32 seconds

==> Builds finished. The artifacts of successful builds are:
--> amazon-ebs.ubuntu: AMIs were created:
eu-west-1: ami-0123456789abcdef2
```

## Managing the Image

Packer only builds images. It does not attempt to manage them in any way. After they're built, it is up to you to launch or destroy them as you see fit.

- To list your AMIs using AWS CLI, run:

```bash
aws ec2 describe-images --owners self
```

- To show only the main fields:

```bash
aws ec2 describe-images --owners self --query 'Images[].[ImageId,Name,CreationDate]' --output table
```

- Example output:

```bash
----------------------------------------------------------------------------
|                              DescribeImages                              |
+-----------------------+---------------------+----------------------------+
|  ami-0123456789abcdef2|  example-01-ubuntu  |  2026-12-13T20:36:42.000Z  |
+-----------------------+---------------------+----------------------------+
```

- Example output (identifiers are synthetic):

```bash
{
    "Images": [
        {
            "PlatformDetails": "Linux/UNIX",
            "UsageOperation": "RunInstances",
            "BlockDeviceMappings": [
                {
                    "Ebs": {
                        "DeleteOnTermination": true,
                        "Iops": 3000,
                        "SnapshotId": "snap-0123456789abcdef0",
                        "VolumeSize": 8,
                        "VolumeType": "gp3",
                        "Throughput": 125,
                        "Encrypted": false
                    },
                    "DeviceName": "/dev/sda1"
                },
                {
                    "DeviceName": "/dev/sdb",
                    "VirtualName": "ephemeral0"
                },
                {
                    "DeviceName": "/dev/sdc",
                    "VirtualName": "ephemeral1"
                }
            ],
            "EnaSupport": true,
            "Hypervisor": "xen",
            "Name": "example-01-ubuntu",
            "RootDeviceName": "/dev/sda1",
            "RootDeviceType": "ebs",
            "SriovNetSupport": "simple",
            "Tags": [
                {
                    "Key": "Name",
                    "Value": "example_01_ubuntu"
                },
                {
                    "Key": "Environment",
                    "Value": "example_01"
                }
            ],
            "VirtualizationType": "hvm",
            "BootMode": "uefi-preferred",
            "ImdsSupport": "v2.0",
            "SourceInstanceId": "i-0123456789abcdef0",
            "DeregistrationProtection": "disabled",
            "SourceImageId": "ami-0123456789abcdef1",
            "SourceImageRegion": "eu-west-1",
            "FreeTierEligible": true,
            "ImageId": "ami-0123456789abcdef2",
            "ImageLocation": "123456789012/example-01-ubuntu",
            "State": "available",
            "OwnerId": "123456789012",
            "CreationDate": "2026-12-13T20:36:42.000Z",
            "Public": false,
            "Architecture": "x86_64",
            "ImageType": "machine"
        }
    ]
}
```

## Retrieving the AMI ID

- Get the AMI ID created by Packer. Keep the same terminal session until the cleanup, or run the command again:

```bash
EXAMPLE_01_AMI_ID=$(aws ec2 describe-images --owners self --filters "Name=name,Values=example-01-ubuntu" --query 'Images | sort_by(@, &CreationDate)[-1].ImageId' --output text)
```

- List from AWS Management Console: [Amazon Machine Images (AMIs) - owned-by-me](https://eu-west-1.console.aws.amazon.com/ec2/home?region=eu-west-1#Images:visibility=owned-by-me)

## Launch an EC2 Instance from the AMI

You can launch an EC2 instance from the created AMI using the AWS Management Console or AWS CLI.

- Launch from AWS Management Console: [Launch Instance Wizard](https://eu-west-1.console.aws.amazon.com/ec2/v2/home?region=eu-west-1#LaunchInstanceWizard:)

## Cleanup AMI and Snapshot

You can remove the AMI by first deregistering it on the AWS AMI management page. Next, delete the associated snapshot on the AWS snapshot management page. It is important to delete the snapshot after deregistering the AMI to avoid incurring storage costs.

- Deregister AMI: [Amazon Machine Images (AMIs) - owned-by-me](https://eu-west-1.console.aws.amazon.com/ec2/home?region=eu-west-1#Images:visibility=owned-by-me)

- Delete snapshot: [Snapshots](https://eu-west-1.console.aws.amazon.com/ec2/v2/home?region=eu-west-1#Snapshots:)

- Alternatively, you can use the AWS CLI to deregister the AMI and delete the snapshot in one command by using the `--delete-associated-snapshots` flag:

```bash
aws ec2 deregister-image --delete-associated-snapshots --image-id ${EXAMPLE_01_AMI_ID}
```

- Example output:

```bash
{
    "Return": true,
    "DeleteSnapshotResults": [
        {
            "SnapshotId": "snap-0123456789abcdef0",
            "ReturnCode": "success"
        }
    ]
}
```
