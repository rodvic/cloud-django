FROM ubuntu:24.04

# Update package list and install dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    less \
    curl \
    unzip \
    python3 \
    python3-pip \
    jq \
    ssh \
    git \
    && rm -rf /var/lib/apt/lists/*

# Install AWS CLI v2
RUN ARCH="$(uname -m)" && \
    curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-${ARCH}.zip" -o "awscliv2.zip" && \
    unzip -q awscliv2.zip && \
    ./aws/install && \
    rm -rf awscliv2.zip aws

# Install Terraform
ENV TERRAFORM_VERSION=1.8.5
RUN ARCH="$(dpkg --print-architecture)" && \
    curl -fsSL "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_${ARCH}.zip" -o terraform.zip && \
    unzip terraform.zip && \
    mv terraform /usr/local/bin/ && \
    rm terraform.zip

# Install Packer
ENV PACKER_VERSION=1.11.2
RUN ARCH="$(dpkg --print-architecture)" && \
    curl -fsSL "https://releases.hashicorp.com/packer/${PACKER_VERSION}/packer_${PACKER_VERSION}_linux_${ARCH}.zip" -o packer.zip && \
    unzip -o packer.zip && \
    mv packer /usr/local/bin/ && \
    rm packer.zip

# Set default command
CMD ["bash"]
