# Elastic Container Registry (ECR)

Back to [AWS overview](README.md) · Next: [VPC](vpc.md)

> Reference: [Amazon Elastic Container Registry (ECR)](https://aws.amazon.com/ecr)

Amazon Elastic Container Registry (ECR) is a fully managed container registry that makes it easy to store, manage, share and deploy your container images and artifacts anywhere.

## ECR Pricing

> Reference: [Amazon Elastic Container Registry (ECR) Pricing](https://aws.amazon.com/ecr/pricing)

Under the previous Free Tier model, new Amazon ECR customers got 500 MB per month of private storage for one year. With the credit-based model, ECR usage is charged against your credits (see the [pricing page](https://aws.amazon.com/ecr/pricing) for current rates and eligibility).

## Create a new repository

- Elastic Container Registry / Create a repository
  - Repository name: `cloud-django`
  - Image tag mutability: `Mutable`
  - Create repository

- URI created: `<ACCOUNT_ID>.dkr.ecr.<REGION>.amazonaws.com/<REPOSITORY>`
  - Example: `985539770271.dkr.ecr.eu-west-1.amazonaws.com/cloud-django`

```bash
aws ecr create-repository --repository-name cloud-django
```

## Configure authentication to ECR for Docker

> Reference: [Private registry authentication in Amazon ECR](https://docs.aws.amazon.com/AmazonECR/latest/userguide/registry_auth.html)

You can use the AWS Management Console, the AWS CLI, or the AWS SDKs to create and manage private repositories. You can also use those methods to perform some actions on images, such as listing or deleting them. These clients use standard AWS authentication methods.

- Account registry URI: `<ACCOUNT_ID>.dkr.ecr.<REGION>.amazonaws.com`

```bash
aws ecr get-login-password --region eu-west-1 | docker login --username AWS --password-stdin 985539770271.dkr.ecr.eu-west-1.amazonaws.com
```

## Docker push to registry

- Docker tag:

> Format: `<ACCOUNT_ID>.dkr.ecr.<REGION>.amazonaws.com/<REPOSITORY>:<TAG>`

```bash
docker tag cloud-django:latest 985539770271.dkr.ecr.eu-west-1.amazonaws.com/cloud-django:latest
```

- Docker push:

```bash
docker push 985539770271.dkr.ecr.eu-west-1.amazonaws.com/cloud-django:latest
```

- Artifacts list:

```bash
aws ecr list-images --repository-name cloud-django
```
