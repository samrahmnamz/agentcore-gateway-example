variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "tool_name" {
  description = "Name for the Lambda tool"
  type        = string
  default     = "hello-world-tool"
}

variable "tool_description" {
  description = "Description of the tool"
  type        = string
  default     = "Returns a Hello World message"
}

variable "vpc_id" {
  description = "VPC ID for Lambda"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for Lambda"
  type        = list(string)
}
