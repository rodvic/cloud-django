# Virtual Private Cloud (VPC)

Back to [AWS overview](README.md) · Previous: [ECR](ecr.md) · Next: [EC2](ec2.md)

> Reference: [VPC documentation](https://docs.aws.amazon.com/vpc/latest/userguide/what-is-amazon-vpc.html)

A VPC is a virtual network that closely resembles a traditional network that you'd operate in your own data center. After you create a VPC, you can add subnets.

## Create a VPC

> An default VPC is created when you create an AWS account. You can create additional VPCs:

- VPC / Your VPCs / Create VPC
  - Name tag - optional: `proupsa-vpc`
  - IPv4 CIDR manual input: `10.0.0.0/16`
  - No IPv6 CIDR block
  - Tenancy: `Default`
  - Create VPC

```bash
aws ec2 create-vpc --cidr-block 10.0.0.0/16 --tag-specifications 'ResourceType=vpc,Tags=[{Key=Name,Value=proupsa-vpc}]'
```

- List VPCs:

```bash
aws ec2 describe-vpcs
```

- VPC ID: `vpc-<ID>`
  - Example: `vpc-0cfb4860343c83f44`

> Route table, dhcp options set, security group and network ACL are created by default. Only interal traffic is allowed by default.

### Configure VPC DNS settings

> Reference: [DNS support in your VPC](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-dns.html)

Domain Name System (DNS) is a standard by which names used on the internet are resolved to their corresponding IP addresses. A DNS hostname is a name that uniquely and absolutely names a computer; it's composed of a host name and a domain name. DNS servers resolve DNS hostnames to their corresponding IP addresses.

> WARNING: DNS hostnames and DNS resolution is required to configure a public RDS database.

- VPC / Your VPCs / `proupsa-vpc` / Actions / Edit VPC settings
  - DNS settings
    - Enable DNS resolution: `Yes`
    - Enable DNS hostnames: `Yes`
    - Save settings

```bash
aws ec2 modify-vpc-attribute --vpc-id vpc-0cfb4860343c83f44 --enable-dns-support
aws ec2 modify-vpc-attribute --vpc-id vpc-0cfb4860343c83f44 --enable-dns-hostnames
```

### Default VPC Route table

> Reference: [Route tables](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Route_Tables.html)

A route table contains a set of rules, called routes, that determine where network traffic from your subnet or gateway is directed.

```bash
aws ec2 describe-route-tables --filters Name=vpc-id,Values=vpc-0cfb4860343c83f44
```

- Route table ID: `rtb-<ID>`
  - Example: `rtb-0fde7ac5d2dfc9922`

### Default VPC Security group

A security group controls the traffic that is allowed to reach and leave the resources that it is associated with. For example, after you associate a security group with an EC2 instance, it controls the inbound and outbound traffic for the instance.

> Reference: [Security groups for your VPC](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_SecurityGroups.html)

```bash
aws ec2 describe-security-groups --filters Name=vpc-id,Values=vpc-0cfb4860343c83f44
```

- Security group ID: `sg-<ID>`
  - Example: `sg-02419826b750cd98a`

## Create subnets

> Reference: [Subnets for your VPC](https://docs.aws.amazon.com/vpc/latest/userguide/configure-subnets.html)

A subnet is a range of IP addresses in your VPC. You can create AWS resources, such as EC2 instances, in specific subnets.

> Subnets are created in a specific Availability Zone. We generally create subnets in multiple Availability Zones for high availability. Regions have multiple Availability Zones, normally three or more.

- VPC / Subnets / Create subnet
  - VPC: `proupsa-vpc`
  - Subnet name: `proupsa-subnet-1`
  - Availability Zone: `eu-west-1c`
  - IPv4 CIDR block: `10.0.0.0/24`
  - Create subnet

```bash
aws ec2 create-subnet --vpc-id vpc-0cfb4860343c83f44 --cidr-block 10.0.0.0/24 --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=proupsa-subnet-1}]' --availability-zone eu-west-1c
```

- VPC / Subnets / Create subnet
  - VPC: `proupsa-vpc`
  - Subnet name: `proupsa-subnet-2`
  - Availability Zone: `eu-west-1b`
  - IPv4 CIDR block: `10.0.1.0/24`
  - Create subnet

```bash
aws ec2 create-subnet --vpc-id vpc-0cfb4860343c83f44 --cidr-block 10.0.1.0/24 --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=proupsa-subnet-2}]' --availability-zone eu-west-1b
```

- VPC / Subnets / Create subnet
  - VPC: `proupsa-vpc`
  - Subnet name: `proupsa-subnet-3`
  - Availability Zone: `eu-west-1a`
  - IPv4 CIDR block: `10.0.2.0/24`
  - Create subnet

```bash
aws ec2 create-subnet --vpc-id vpc-0cfb4860343c83f44 --cidr-block 10.0.2.0/24 --tag-specifications 'ResourceType=subnet,Tags=[{Key=Name,Value=proupsa-subnet-3}]' --availability-zone eu-west-1a
```

- Subnet ID: `subnet-<ID>`
  - Example: `subnet-048febcd087669823` (eu-west-1c)
  - Example: `subnet-0906a1e5835327b69` (eu-west-1b)
  - Example: `subnet-02be1dff315c314da` (eu-west-1a)

- List VPC subnets:

```bash
aws ec2 describe-subnets --filters Name=vpc-id,Values=vpc-0cfb4860343c83f44
```

## Create an internet gateway

> Reference: [Internet gateways](https://docs.aws.amazon.com/vpc/latest/userguide/VPC_Internet_Gateway.html)

An internet gateway is a horizontally scaled, redundant, and highly available VPC component that allows communication between your VPC and the internet. It supports IPv4 and IPv6 traffic. It does not cause availability risks or bandwidth constraints on your network traffic.

- VPC / Internet Gateways / Create internet gateway
  - Name tag: `proupsa-igw`
  - Create internet gateway

```bash
aws ec2 create-internet-gateway --tag-specifications 'ResourceType=internet-gateway,Tags=[{Key=Name,Value=proupsa-igw}]'
```

- Internet gateway ID: `igw-<ID>`
  - Example: `igw-0d7e090508c5232ae`

### Attach internet gateway to VPC

- VPC / Internet Gateways / `proupsa-igw` / Actions / Attach to VPC
  - VPC: `proupsa-vpc`
  - Attach internet gateway

```bash
aws ec2 attach-internet-gateway --vpc-id "vpc-0cfb4860343c83f44" --internet-gateway-id "igw-0d7e090508c5232ae" --region eu-west-1
```

### Add route to internet gateway

- VPC / Route Tables / `rtb-0fde7ac5d2dfc9922` / Routes / Edit routes / Add route
  - Destination: `0.0.0.0/0`
  - Target: `Internet Gateway` / `proupsa-igw`
  - Save changes

```bash
aws ec2 create-route --route-table-id "rtb-0fde7ac5d2dfc9922" --destination-cidr-block "0.0.0.0/0" --gateway-id "igw-0d7e090508c5232ae"
```
