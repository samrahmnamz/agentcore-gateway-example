terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.33"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

data "terraform_remote_state" "policy_engine" {
  backend = "local"

  config = {
    path = "../0-policy-engine/terraform.tfstate"
  }
}

data "aws_iam_policy_document" "gateway_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["bedrock-agentcore.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "gateway" {
  name               = "${var.gateway_name}-role"
  assume_role_policy = data.aws_iam_policy_document.gateway_assume.json
}

resource "aws_iam_role_policy" "gateway_policy_engine" {
  name_prefix = "${var.gateway_name}-policy-engine-"
  role        = aws_iam_role.gateway.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "bedrock-agentcore:GetPolicyEngine",
          "bedrock-agentcore:GetPolicy",
          "bedrock-agentcore:ListPolicies",
          "bedrock-agentcore:EvaluatePolicy",
          "bedrock-agentcore:InvokeGateway",
          "bedrock-agentcore:GetGatewayTarget",
          "bedrock-agentcore:AuthorizeAction",
          "bedrock-agentcore:PartiallyAuthorizeActions"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "bedrock:InvokeInlineAgent",
          "bedrock:InvokeAgent"
        ]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "lambda:InvokeFunction"
        Resource = "*"
      }
    ]
  })
}

resource "aws_bedrockagentcore_gateway" "main" {
  name            = var.gateway_name
  role_arn        = aws_iam_role.gateway.arn
  authorizer_type = "AWS_IAM"
  protocol_type   = "MCP"
}

/*
Policy engine attachment is intentionally disabled for now.
resource "null_resource" "attach_policy_engine" {
  triggers = {
    gateway_id        = aws_bedrockagentcore_gateway.main.gateway_id
    policy_engine_arn = data.terraform_remote_state.policy_engine.outputs.policy_engine_arn
  }

  provisioner "local-exec" {
    command = <<EOF
aws bedrock-agentcore-control update-gateway \
  --gateway-identifier "${aws_bedrockagentcore_gateway.main.gateway_id}" \
  --name "${var.gateway_name}" \
  --role-arn "${aws_iam_role.gateway.arn}" \
  --protocol-type "MCP" \
  --authorizer-type "AWS_IAM" \
  --policy-engine-configuration '{"arn":"${data.terraform_remote_state.policy_engine.outputs.policy_engine_arn}","mode":"ENFORCE"}' \
  --region ${var.aws_region}
EOF
  }

  depends_on = [aws_bedrockagentcore_gateway.main, aws_iam_role_policy.gateway_policy_engine]
}
*/
