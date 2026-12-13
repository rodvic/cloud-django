# Azure services

> Build django docker image: [Django build](../django/README.md)
>
> Reference: [Azure free account](https://azure.microsoft.com/en-us/free)

## Azure free account

New customers get (checked December 2026):

- **$200 credit** to use on Azure services **within 30 days**. After 30 days or once the credit is used, whichever comes first, you must move to pay-as-you-go to keep using services; otherwise the account and its services are disabled. If you upgrade before day 30, the unused credit remains available for the full 30 days.
- **12 months of free monthly amounts** of 20+ services (new customers only, and you must move to pay-as-you-go within the first 30 days to keep receiving them). Examples: 750 hours each of B1s, B2pts v2 and B2ats v2 burstable VMs; 750 hours of Azure Database for MySQL or PostgreSQL Flexible Server (Burstable B1MS, 32 GB storage); 1 Standard Azure Container Registry (100 GB storage); 5 GB of Cloud Shell storage.
- **Always-free services** (65+), with monthly limits. Examples: Azure Functions (1 million requests), Azure Container Apps (2 million requests), App Service (up to 10 web or API apps), Azure DevOps (5 users).
- The credit cannot be used for Azure Marketplace purchases or Spot virtual machines. The offer is not available in every country.

The lists above are partial; see the [full list of free services](https://azure.microsoft.com/en-us/pricing/free-services) and the offer terms for the exact limits.

> NOTE: you can use an azurecli client in docker for az commands:

```bash
docker run --rm -it mcr.microsoft.com/azure-cli bash
```

## Azure Active Directory

> Reference: <https://azure.microsoft.com/en-us/products/active-directory/>

- Secure your environment with multicloud identity and access management

### App registrations

- New app
- Certificates & secrets | New client secret
  - Get AZURE_TENANT_ID - Directory (tenant) ID
  - Get AZURE_CLIENT_ID - Application (client) ID
  - Get AZURE_CLIENT_SECRET - Client secret

## Subscriptions

- Get AZURE_SUBSCRIPTION_ID - Subscription ID

### Access control (IAM)

- Assign permissions (roles) to user/app on a subscription

### Resource providers

### azurecli login commands

```bash
# AZ login with user/password
az login --use-device-code

## OR
## AZ login with service-principal (AZURE_TENANT_ID / AZURE_CLIENT_ID / AZURE_CLIENT_SECRET)
az login --service-principal -u <AZURE_CLIENT_ID> -p "<AZURE_CLIENT_SECRET>" --tenant <AZURE_TENANT_ID>

# List subscriptions
az account show

# Change default subscription
az account set -s <AZURE_SUBSCRIPTION_ID>
```

## Resource group

### Create

- Name: pro-upsa-acr
- Location: northeurope

```bash
# Create
az group create -n pro-upsa-acr -l northeurope

# List
az group list
```

## Azure Container Registry

> Reference: <https://docs.microsoft.com/en-gb/azure/container-registry/container-registry-get-started-docker-cli>

- An Azure container registry stores and manages private container images and other artifacts, similar to the way Docker Hub stores public Docker container images.

### Create Container registries

- resource group: pro-upsa-acr
- name: proupsaacr
- sku: basic

```bash
# Create registry
az acr create -n proupsaacr -g pro-upsa-acr --sku basic

# Enable Administrator Account
az acr update -n proupsaacr --admin-enabled true

# List registries
az acr list -o tsv

# List access keys (username/passwords) of registry
az acr credential show --name proupsaacr

# Container Registry login (automatic docker login)
az acr login --name proupsaacr

## OR
## docker login container registry
docker login proupsaacr.azurecr.io
```

### Docker push to registry

Docker tag:

```bash
docker tag cloud-django:latest proupsaacr.azurecr.io/cloud-django:latest
```

Docker push:

```bash
docker push proupsaacr.azurecr.io/cloud-django:latest
```

## Azure Virtual Machines

- Username: adminuser

- Image: Ubuntu Server 18.04 LTS

- SSH Access:

```bash
ssh adminuser@PUBLICIP
sudo -i
```

- configure vm and docker run:

```bash
# Install docker service
apt-get update
apt-get install -y docker.io curl

# Install AZ CLI
curl -sL https://aka.ms/InstallAzureCLIDeb | bash

# AZ login
az login --use-device-code

# Container Registry login
az acr login --name proupsaacr

# Docker Run
docker run -d -p 8000:8000 proupsaacr.azurecr.io/cloud-django:latest
```

> Add port 8000 to Network Security Group

### VM create command with ssh-keys

```bash
# Create VM
az vm create -n MyVm -g pro-upsa-acr \
            --image ubuntults --size Standard_DS2_v2 \
            --generate-ssh-keys

# Connect
ssh $(whoami)@PUBLICIP
```

## Azure Deployment Services

### Container Instances

> Reference: <https://azure.microsoft.com/en-gb/products/container-instances/#overview>

- Easily run containers on Azure without managing servers.

#### Deploy from template

> URL: <https://portal.azure.com/#create/Microsoft.Template>

- file: ./templates/container_service.json
  - Change <REGISTRY_NAME> and <REGISTRY_PASSWORD> for imageRegistryCredentials

### Azure Kubernetes Service (AKS)

> Reference: <https://azure.microsoft.com/en-gb/products/kubernetes-service/>

- Build and scale with managed Kubernetes

> From azure repository path

```bash
# Create AKS
az aks create --resource-group pro-upsa-acr --name myAKSCluster --node-count 1 --generate-ssh-keys

# AKS List
az aks list -o tsv

# Install kubectl-cli
az aks install-cli

# Connect with kubectl
az aks get-credentials --resource-group pro-upsa-acr --name myAKSCluster --admin

# Create kubernetes resources
## Change <REGISTRY_NAME> and <REGISTRY_PASSWORD> for upsa-registry secret
### Encode .dockerconfigjson to base64. Example:
####  .dockerconfigjson: >-
####    eyAiYXV0aHMiOg==

kubectl apply -f ./kubernetes/resources.yml

# List all kubernetes resources
kubectl -n upsa get all

# Run other pod and get bash
kubectl -n upsa run -it --rm mypod --image=ubuntu:18.04 -- bash
```

## Other Azure Services

### Database Services

> Reference: <https://azure.microsoft.com/en-gb/products/category/databases/>

- Azure offers a choice of fully managed relational, NoSQL, and in-memory databases, spanning proprietary and open-source engines, to fit the needs of modern app developers.

### Storage accounts

> Reference: <https://learn.microsoft.com/en-us/azure/storage/common/storage-account-overview>

- An Azure storage account contains all of your Azure Storage data objects, including blobs, file shares, queues, tables, and disks.

### Azure HDInsight

> Reference: <https://azure.microsoft.com/en-gb/products/hdinsight/#features>

- Provision cloud Hadoop, Spark, R Server, HBase, and Storm clusters

### Databricks

> Reference: <https://azure.microsoft.com/en-gb/products/databricks/>

- Design AI with Apache Spark™-based analytics

- Tutorial: Query data with notebooks: <https://learn.microsoft.com/en-us/azure/databricks/getting-started/quick-start>
- Tutorial: ML engineering: <https://learn.microsoft.com/en-us/azure/databricks/getting-started/ml-quick-start>
