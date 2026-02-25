output "lambda_function_arn" {
  description = "Lambda function ARN"
  value       = aws_lambda_function.tool.arn
}

output "lambda_function_name" {
  description = "Lambda function name"
  value       = aws_lambda_function.tool.function_name
}

output "gateway_target_id" {
  description = "Gateway Target ID"
  value       = aws_bedrockagentcore_gateway_target.tool.target_id
}

output "aws_region" {
  description = "AWS region"
  value       = var.aws_region
}

output "policy_engine_id" {
  description = "Policy Engine ID for creating Cedar policies"
  value       = data.terraform_remote_state.policy_engine.outputs.policy_engine_id
}
