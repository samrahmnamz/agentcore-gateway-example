terraform {
  required_providers {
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

resource "null_resource" "policy_engine" {
  triggers = {
    name = replace(var.policy_engine_name, "-", "_")
  }

  provisioner "local-exec" {
    command = <<EOF_CREATE
POLICY_ENGINE_NAME=$(echo "${var.policy_engine_name}" | tr '-' '_')
RESPONSE=$(aws bedrock-agentcore-control create-policy-engine \
  --name "$POLICY_ENGINE_NAME" \
  --region ${var.aws_region})
echo "$RESPONSE" | jq -r '.policyEngineId' > ${path.module}/policy_engine_id.txt
echo "$RESPONSE" | jq -r '.policyEngineArn' > ${path.module}/policy_engine_arn.txt
EOF_CREATE
  }

  provisioner "local-exec" {
    when    = destroy
    command = "echo 'Policy engine cleanup requires manual deletion via AWS CLI'"
  }
}

data "local_file" "policy_engine_id" {
  filename   = "${path.module}/policy_engine_id.txt"
  depends_on = [null_resource.policy_engine]
}

data "local_file" "policy_engine_arn" {
  filename   = "${path.module}/policy_engine_arn.txt"
  depends_on = [null_resource.policy_engine]
}
