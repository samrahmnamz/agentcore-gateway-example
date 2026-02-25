#!/bin/bash
set -e

echo "=== AgentCore Gateway Cleanup ==="
echo ""

# Destroy in reverse order
echo "Step 1: Destroying Lambda Tool..."
cd 2-lambda-tool
if [ -d .terraform ]; then
    terraform destroy -auto-approve
    echo "Lambda tool destroyed"
else
    echo "Lambda tool not initialized, skipping"
fi

echo ""
echo "Step 2: Destroying Gateway..."
cd ../1-gateway
if [ -d .terraform ]; then
    terraform destroy -auto-approve
    echo "Gateway destroyed"
else
    echo "Gateway not initialized, skipping"
fi

echo ""
echo "Step 3: Destroying Policy Engine stage..."
cd ../0-policy-engine
if [ -d .terraform ]; then
    terraform destroy -auto-approve
    echo "Policy engine stage destroyed"
else
    echo "Policy engine stage not initialized, skipping"
fi

echo ""
echo "Note: Policy engine resource may still require manual deletion via AWS CLI."
echo "=== Cleanup Complete ==="
