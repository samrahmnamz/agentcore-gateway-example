# AgentCore Policy Engine

Creates an AWS Bedrock AgentCore Policy Engine.

## Prerequisites

- AWS CLI configured
- jq

## Resources

- Policy Engine (created via AWS CLI local-exec)

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform apply
```

## Outputs

- `policy_engine_id` - Policy engine ID
- `policy_engine_arn` - Policy engine ARN
