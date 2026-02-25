# AgentCore Gateway Example

Complete example showing how to deploy an AgentCore Gateway with Lambda tools using Terraform.

## Structure

```
agentcore-gateway-example/
├── 0-policy-engine/    # Deploy first - creates the policy engine
├── 1-gateway/          # Deploy second - creates the gateway
├── 2-lambda-tool/      # Deploy third - creates Lambda and attaches to gateway
├── deploy.sh           # Automated deployment script
└── README.md           # This file
```

## Prerequisites

- Terraform >= 1.0
- AWS CLI configured
- jq
- VPC with private subnets (for Lambda)

## Quick Start

### Option 1: Automated Deployment

```bash
cd agentcore-gateway-example
./deploy.sh
```

### Option 2: Manual Deployment

```bash
# Step 0: Deploy Policy Engine
cd 0-policy-engine
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform apply

# Step 1: Deploy Gateway
cd ../1-gateway
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform apply

# Step 2: Deploy Lambda Tool (automatically reads gateway and policy engine state)
cd ../2-lambda-tool
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with vpc_id and subnet_ids only

terraform init
terraform apply
```

## What Gets Created

### 0-policy-engine
- AgentCore Policy Engine

### 1-gateway
- AgentCore Gateway
- Gateway IAM Role

### 2-lambda-tool
- Lambda Function (Hello World in private VPC)
- Lambda IAM Role
- Security Group
- Gateway Target (tool registration)
- IAM Policy (adds invoke permission to gateway role)
- Note: Cedar policy attachment is temporarily disabled

## Cleanup

```bash
# Remove in reverse order
cd 2-lambda-tool
terraform destroy

cd ../1-gateway
terraform destroy

cd ../0-policy-engine
terraform destroy
```

## Adding More Tools

Copy the `2-lambda-tool` directory and modify:

```bash
cp -r 2-lambda-tool 3-another-tool
cd 3-another-tool
# Update tool_name in terraform.tfvars
terraform init
terraform apply
```
