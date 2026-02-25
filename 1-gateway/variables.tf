variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "gateway_name" {
  description = "Name for the AgentCore Gateway"
  type        = string
  default     = "agentcore-gateway"
}
