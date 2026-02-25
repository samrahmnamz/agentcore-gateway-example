terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.33"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.9"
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

data "terraform_remote_state" "gateway" {
  backend = "local"

  config = {
    path = "../1-gateway/terraform.tfstate"
  }
}

data "terraform_remote_state" "policy_engine" {
  backend = "local"

  config = {
    path = "../0-policy-engine/terraform.tfstate"
  }
}

resource "aws_security_group" "lambda" {
  name_prefix = "${var.tool_name}-sg-"
  description = "Security group for Lambda tool"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_iam_role" "lambda" {
  name_prefix = "${var.tool_name}-lambda-role-"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_vpc" {
  role       = aws_iam_role.lambda.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

data "archive_file" "lambda_code" {
  type        = "zip"
  source_file = "${path.module}/lambda/hello_world.py"
  output_path = "${path.module}/lambda.zip"
}

resource "aws_lambda_function" "tool" {
  filename         = data.archive_file.lambda_code.output_path
  function_name    = var.tool_name
  role             = aws_iam_role.lambda.arn
  handler          = "hello_world.handler"
  source_code_hash = data.archive_file.lambda_code.output_base64sha256
  runtime          = "python3.13"

  vpc_config {
    subnet_ids         = var.subnet_ids
    security_group_ids = [aws_security_group.lambda.id]
  }
}

data "aws_iam_role" "gateway" {
  name = basename(data.terraform_remote_state.gateway.outputs.gateway_role_arn)
}

resource "aws_iam_role_policy" "gateway_invoke" {
  name_prefix = "${var.tool_name}-invoke-"
  role        = data.aws_iam_role.gateway.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["lambda:InvokeFunction"]
        Resource = aws_lambda_function.tool.arn
      },
      {
        Effect = "Allow"
        Action = [
          "bedrock-agentcore:GetGateway",
          "bedrock-agentcore:ListGatewayTargets",
          "bedrock-agentcore:InvokeInlineAgent"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "time_sleep" "wait_for_iam" {
  depends_on      = [aws_iam_role_policy.gateway_invoke]
  create_duration = "10s"
}

resource "aws_bedrockagentcore_gateway_target" "tool" {
  name               = var.tool_name
  gateway_identifier = data.terraform_remote_state.gateway.outputs.gateway_id
  description        = var.tool_description

  credential_provider_configuration {
    gateway_iam_role {}
  }

  target_configuration {
    mcp {
      lambda {
        lambda_arn = aws_lambda_function.tool.arn

        tool_schema {
          inline_payload {
            name        = var.tool_name
            description = var.tool_description

            input_schema {
              type        = "object"
              description = "Input parameters for hello world"

              property {
                name        = "message"
                type        = "string"
                description = "Optional message to include"
                required    = false
              }

              property {
                name        = "transaction_amount"
                type        = "integer"
                description = "Transaction amount"
                required    = false
              }
            }

            output_schema {
              type = "object"

              property {
                name     = "message"
                type     = "string"
                required = true
              }
            }
          }
        }
      }
    }
  }

  depends_on = [time_sleep.wait_for_iam]
}

/*
Tool Cedar policy creation is intentionally disabled for now.
resource "null_resource" "tool_policy" {
  triggers = {
    policy_engine_id = data.terraform_remote_state.policy_engine.outputs.policy_engine_id
    gateway_arn      = data.terraform_remote_state.gateway.outputs.gateway_arn
    tool_name        = var.tool_name
  }

  provisioner "local-exec" {
    command = <<EOF
POLICY_NAME=$(echo "${var.tool_name}_permit_under_15k" | tr '-' '_')
TOOL_ACTION="${var.tool_name}___${var.tool_name}"
cat > /tmp/policy_$${POLICY_NAME}.json <<POLICY
{
  "cedar": {
    "statement": "permit(principal, action == AgentCore::Action::$${TOOL_ACTION}, resource == AgentCore::Gateway::${data.terraform_remote_state.gateway.outputs.gateway_arn}) when { context.input.transaction_amount < 15000 };"
  }
}
POLICY
aws bedrock-agentcore-control create-policy \
  --name "$${POLICY_NAME}" \
  --policy-engine-id "${data.terraform_remote_state.policy_engine.outputs.policy_engine_id}" \
  --validation-mode FAIL_ON_ANY_FINDINGS \
  --definition file:///tmp/policy_$${POLICY_NAME}.json \
  --region ${var.aws_region} || true
rm /tmp/policy_$${POLICY_NAME}.json
EOF
  }

  provisioner "local-exec" {
    when    = destroy
    command = "echo 'Policy cleanup requires manual deletion via AWS CLI'"
  }

  depends_on = [aws_bedrockagentcore_gateway_target.tool]
}
*/
