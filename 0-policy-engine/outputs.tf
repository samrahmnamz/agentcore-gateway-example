output "policy_engine_id" {
  description = "Policy Engine ID"
  value       = trimspace(data.local_file.policy_engine_id.content)
}

output "policy_engine_arn" {
  description = "Policy Engine ARN"
  value       = trimspace(data.local_file.policy_engine_arn.content)
}
