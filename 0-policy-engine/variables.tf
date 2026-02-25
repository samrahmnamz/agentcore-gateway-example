variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "policy_engine_name" {
  description = "Name for the AgentCore policy engine"
  type        = string
  default     = "agentcore-policy-engine"
}
