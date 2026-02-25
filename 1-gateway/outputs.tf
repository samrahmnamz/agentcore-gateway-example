output "gateway_id" {
  description = "Gateway ID"
  value       = aws_bedrockagentcore_gateway.main.gateway_id
}

output "gateway_arn" {
  description = "Gateway ARN"
  value       = aws_bedrockagentcore_gateway.main.gateway_arn
}

output "gateway_role_arn" {
  description = "Gateway IAM role ARN"
  value       = aws_iam_role.gateway.arn
}

output "policy_engine_id" {
  description = "Policy Engine ID"
  value       = data.terraform_remote_state.policy_engine.outputs.policy_engine_id
}
