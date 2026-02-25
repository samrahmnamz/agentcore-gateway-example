# AgentCore Gateway Lambda Tool

Creates a Lambda function and attaches it as a tool to an existing AgentCore Gateway.

## Prerequisites

Deploy the `0-policy-engine` and `1-gateway` projects first. This project automatically retrieves:
- `gateway_id` from gateway terraform state
- `gateway_role_arn` from gateway terraform state
- `policy_engine_id` from policy engine terraform state

## Resources

- Lambda Function (in private VPC)
- Lambda IAM Role
- Security Group
- Gateway Target (tool registration)
- IAM Policy (adds invoke permission to gateway role)
- Note: Cedar policy creation/attachment is temporarily disabled

## Usage

```bash
# 1. Deploy policy engine and gateway first
cd ../0-policy-engine
terraform apply

cd ../1-gateway
terraform apply

# 2. Deploy Lambda tool (automatically reads gateway state)
cd ../2-lambda-tool
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with vpc_id and subnet_ids only
terraform init
terraform apply
```

## Outputs

- `lambda_function_arn` - Lambda ARN
- `gateway_target_id` - Tool registration ID
