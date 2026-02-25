# AgentCore Gateway

Creates an AWS Bedrock AgentCore Gateway.

## Prerequisites

Deploy the `0-policy-engine` project first. This project reads:
- `policy_engine_id` from policy engine terraform state
- `policy_engine_arn` from policy engine terraform state

## Resources

- AgentCore Gateway
- IAM Role for Gateway

Note: policy engine attachment to the gateway is temporarily disabled.

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform apply
```

## Outputs

- `gateway_id` - Use this when attaching tools
- `gateway_arn` - Gateway ARN
- `gateway_role_arn` - IAM role ARN (update this to add Lambda invoke permissions)
- `policy_engine_id` - Retrieved from `0-policy-engine` state
