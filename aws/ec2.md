# Elastic Compute Cloud (EC2)

Back to [AWS overview](README.md) · Requires: [ECR](ecr.md), [VPC](vpc.md) · Next: [S3](s3.md)

> Reference: [Amazon EC2 documentation](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/concepts.html)

Amazon Elastic Compute Cloud (Amazon EC2) provides on-demand, scalable computing capacity in the Amazon Web Services (AWS) Cloud. Using Amazon EC2 reduces hardware costs so you can develop and deploy applications faster. You can use Amazon EC2 to launch as many or as few virtual servers as you need, configure security and networking, and manage storage.

## EC2 Pricing

> Reference: [Amazon EC2 Pricing](https://aws.amazon.com/ec2/pricing)

Free tier: under the previous model, the first 12 months included 750 hours per month of t2.micro (or t3.micro) usage, 750 hours of public IPv4 address usage, 30 GiB of EBS storage, 2 million I/Os, 1 GB of snapshots and 100 GB of bandwidth. With the credit-based model, EC2, EBS, public IPv4 addresses and data transfer are charged against your credits (up to $200 within the first 6 months on the Free plan). Stop or terminate the instance when you finish to avoid consuming credits, and check which instance types are available on the Free plan in the console and on the [pricing page](https://aws.amazon.com/ec2/pricing).

## Create a key pair

> Reference: [Amazon EC2 key pairs](https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/ec2-key-pairs.html)

A key pair, consisting of a public key and a private key, is a set of security credentials that you use to prove your identity when connecting to an Amazon EC2 instance. For Linux instances, the private key allows you to securely SSH into your instance. For Windows instances, the private key is required to decrypt the administrator password, which you then use to connect to your instance.

- EC2 / Key Pairs / Create key pair
  - Key pair name: `proupsa-ec2-key-pair`
  - File format: `pem`
  - Create key pair

```bash
aws ec2 create-key-pair --key-name proupsa-ec2-key-pair --query 'KeyMaterial' --output text > proupsa-ec2-key-pair.pem
```

## Create an EC2 instance

- EC2 / Instances / Launch instances
  - Name and tags
    - Name: `proupsa-ec2`
  - Application and OS images (Amazon Machine Image)
    - Amazon Machine Image (AMI): `Ubuntu Server 24.04 LTS (HVM), SSD Volume Type` (Free tier eligible, covered by credits)
    - Architecture: `64-bit (x86)`
    - Username: `ubuntu`
  - Instance Type
    - t2.micro (Free tier eligible; if the console marks another type, such as t3.micro, as eligible for your account, use that one)
  - Key pair (login):
    - Key pair name - required: `proupsa-ec2-key-pair`
  - Network settings
    - VPC - required: `proupsa-vpc`
    - Subnet: `proupsa-subnet`
    - Auto-assign Public IP: `Enable`
    - Firewall (security group):
      - Select existing security group: `sg-02419826b750cd98a` (default)
  - Configure storage
    - Root volume size: `8 GiB` (EBS storage is charged against your credits; under the previous model, eligible customers got up to 30 GB of EBS General Purpose (SSD) or Magnetic storage)
  - Summary
    - Number of instances: `1`
    - Launch instance

```bash
aws ec2 run-instances --image-id "ami-03fd334507439f4d1" --instance-type "t2.micro" --key-name "proupsa-ec2-key-pair" --block-device-mappings '{"DeviceName":"/dev/sda1","Ebs":{"Encrypted":false,"DeleteOnTermination":true,"Iops":3000,"SnapshotId":"snap-0f5e377686a0097e0","VolumeSize":8,"VolumeType":"gp3","Throughput":125}}' --network-interfaces '{"SubnetId":"subnet-048febcd087669823","AssociatePublicIpAddress":true,"DeviceIndex":0,"Groups":["sg-02419826b750cd98a"]}' --credit-specification '{"CpuCredits":"standard"}' --tag-specifications '{"ResourceType":"instance","Tags":[{"Key":"Name","Value":"proupsa-ec2"}]}' --metadata-options '{"HttpEndpoint":"enabled","HttpPutResponseHopLimit":2,"HttpTokens":"required"}' --private-dns-name-options '{"HostnameType":"ip-name","EnableResourceNameDnsARecord":false,"EnableResourceNameDnsAAAARecord":false}' --count "1"
```

- List EC2 instances:

```bash
aws ec2 describe-instances
```

- Instance ID: `i-<ID>`
  - Example: `i-09385e02cbc11ef61`
- Public IPv4 address:
  - Example: `3.253.30.135`
- Username: `ubuntu`

## Security group rules

> Reference: [Security group rules](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_SecurityGroups.html)

Allow inbound traffic to the EC2 instance to SSH (port 22) and Django application (port 8000).

- EC2 / Security Groups / `sg-02419826b750cd98a` / Inbound rules / Edit inbound rules
  - Add rule
    - Type: `SSH`
    - Protocol: `TCP`
    - Port range: `22`
    - Source: `Anywhere`
  - Add rule
    - Type: `Custom TCP`
    - Protocol: `TCP`
    - Port range: `8000`
    - Source: `Anywhere`

```bash
aws ec2 authorize-security-group-ingress --group-id sg-02419826b750cd98a --protocol tcp --port 22 --cidr 0.0.0.0/0
aws ec2 authorize-security-group-ingress --group-id sg-02419826b750cd98a --protocol tcp --port 8000 --cidr 0.0.0.0/0
```

> WARNING: It is recommended to restrict the source IP address to your own IP address. 'Anywhere' is used for demonstration purposes. Get your IP address: [What is my IP address?](https://www.whatismyip.com)

## Connect to EC2 instance

- SSH connection:

> Format: `ssh -i proupsa-ec2-key-pair.pem ubuntu@<PUBLIC_IP>`

```bash
chmod 400 proupsa-ec2-key-pair.pem
ssh -i proupsa-ec2-key-pair.pem ubuntu@3.253.30.135
```

- Configure VM and docker run:

```bash
# root user
sudo -i

# Install docker service
apt-get update
apt-get install -y docker.io unzip

# Install awscli
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install

# AWS login with environment variables to ECR
export AWS_ACCESS_KEY_ID=AWS_ACCESS_KEY_ID
export AWS_SECRET_ACCESS_KEY=AWS_SECRET_ACCESS_KEY
export AWS_DEFAULT_REGION=eu-west-1

# Configure authentication to ECR for Docker
aws ecr get-login-password --region eu-west-1 | docker login --username AWS --password-stdin 985539770271.dkr.ecr.eu-west-1.amazonaws.com

# Docker Run
docker run --pull always -d -p 8000:8000 985539770271.dkr.ecr.eu-west-1.amazonaws.com/cloud-django:latest
```

- Access the application:
  - URL: `http://3.253.30.135:8000`

## Terminate EC2 instance (Delete)

- EC2 / Instances / `proupsa-ec2` / Actions / Instance State / Terminate instance
  - Terminate

```bash
aws ec2 terminate-instances --instance-ids i-09385e02cbc11ef61
```
