#!/bin/bash
set -e

echo "=== AgentCore Gateway Deployment ==="
echo ""

# Check prerequisites
if ! command -v terraform &> /dev/null; then
    echo "Error: terraform not found"
    exit 1
fi

if ! command -v aws &> /dev/null; then
    echo "Error: aws CLI not found"
    exit 1
fi

if ! command -v jq &> /dev/null; then
    echo "Error: jq not found"
    exit 1
fi

# Step 0: Deploy Policy Engine
echo "Step 0: Deploying Policy Engine..."
cd 0-policy-engine

if [ ! -f terraform.tfvars ]; then
    echo "Error: 0-policy-engine/terraform.tfvars not found"
    echo "Copy terraform.tfvars.example and configure it"
    exit 1
fi

terraform init -upgrade
terraform apply -auto-approve

POLICY_ENGINE_ID=$(terraform output -raw policy_engine_id)

echo ""
echo "Policy engine deployed successfully!"
echo "  Policy Engine ID: $POLICY_ENGINE_ID"
echo ""

# Step 1: Deploy Gateway
echo "Step 1: Deploying Gateway..."
cd ../1-gateway

if [ ! -f terraform.tfvars ]; then
    echo "Error: 1-gateway/terraform.tfvars not found"
    echo "Copy terraform.tfvars.example and configure it"
    exit 1
fi

terraform init -upgrade
terraform apply -auto-approve

GATEWAY_ID=$(terraform output -raw gateway_id)
GATEWAY_ROLE_ARN=$(terraform output -raw gateway_role_arn)

echo ""
echo "Gateway deployed successfully!"
echo "  Gateway ID: $GATEWAY_ID"
echo "  Gateway Role ARN: $GATEWAY_ROLE_ARN"
echo ""

# Step 2: Deploy Lambda Tool
echo "Step 2: Deploying Lambda Tool..."
cd ../2-lambda-tool

if [ ! -f terraform.tfvars ]; then
    echo "Error: 2-lambda-tool/terraform.tfvars not found"
    echo "Copy terraform.tfvars.example and configure it"
    exit 1
fi

terraform init -upgrade
terraform apply -auto-approve

LAMBDA_ARN=$(terraform output -raw lambda_function_arn)
TARGET_ID=$(terraform output -raw gateway_target_id)

echo ""
echo "=== Deployment Complete ==="
echo ""
echo "Policy Engine ID: $POLICY_ENGINE_ID"
echo "Gateway ID: $GATEWAY_ID"
echo "Lambda ARN: $LAMBDA_ARN"
echo "Target ID: $TARGET_ID"
echo ""
echo "Test Lambda:"
echo "  aws lambda invoke --function-name $(terraform output -raw lambda_function_name) --payload '{}' response.json"
