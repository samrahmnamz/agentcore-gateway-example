#!/usr/bin/env python3
"""
Invoke AgentCore Gateway using MCP (Model Context Protocol).
Based on: https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/gateway-using-mcp-call.html
"""
import boto3
import json
import sys
import requests
from botocore.auth import SigV4Auth
from botocore.awsrequest import AWSRequest

def invoke_gateway_mcp(gateway_id, tool_name, transaction_amount, region='us-east-1'):
    """Invoke gateway using MCP protocol over SSE."""
    
    # Get gateway details using bedrock-agentcore-control client
    client = boto3.client('bedrock-agentcore-control', region_name=region)
    
    print(f"Gateway ID: {gateway_id}")
    print("-" * 50)
    
    try:
        # Get gateway information
        print("\n[1] Getting gateway details...")
        response = client.get_gateway(gatewayIdentifier=gateway_id)
        
        gateway_url = response.get('gatewayUrl')
        print(f"Gateway Name: {response.get('name')}")
        print(f"Gateway ARN: {response.get('gatewayArn')}")
        print(f"Gateway URL: {gateway_url}")
        print(f"Status: {response.get('status')}")
        print(f"Protocol: {response.get('protocolType')}")
        
        if not gateway_url:
            print("\n✗ No gatewayUrl found")
            sys.exit(1)
        
        endpoint = gateway_url
        
        # List available tools via MCP
        print("\n[2] Listing available tools via MCP...")
        print(f"Endpoint: {endpoint}")
        
        list_tools_request = {
            "jsonrpc": "2.0",
            "id": 1,
            "method": "tools/list"
        }
        
        try:
            mcp_response = send_mcp_request(endpoint, list_tools_request, region)
            print(f"\nAvailable tools:")
            if 'result' in mcp_response and 'tools' in mcp_response['result']:
                for tool in mcp_response['result']['tools']:
                    print(f"  ✓ {tool.get('name')} - {tool.get('description', 'N/A')}")
            else:
                print(f"  Response: {json.dumps(mcp_response, indent=2)}")
        except:
            print("  Skipping list (no permit policy for ListTools)")
        
        # Call the tool via MCP
        print(f"\n[3] Calling tool: {tool_name}...")
        print(f"Transaction Amount: {transaction_amount}")
        call_tool_request = {
            "jsonrpc": "2.0",
            "id": 2,
            "method": "tools/call",
            "params": {
                "name": tool_name,
                "arguments": {
                    "message": "Test message from MCP client",
                    "transaction_amount": transaction_amount
                }
            }
        }
        
        tool_response = send_mcp_request(endpoint, call_tool_request, region)
        print(f"\nTool Response:")
        print(json.dumps(tool_response, indent=2))
        
    except Exception as e:
        print(f"\n✗ Error: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)

def send_mcp_request(endpoint, payload, region):
    """Send MCP request with AWS SigV4 authentication."""
    
    session = boto3.Session()
    credentials = session.get_credentials()
    
    request = AWSRequest(
        method='POST',
        url=endpoint,
        data=json.dumps(payload),
        headers={
            'Content-Type': 'application/json',
            'Accept': 'application/json'
        }
    )
    
    SigV4Auth(credentials, 'bedrock-agentcore', region).add_auth(request)
    
    response = requests.post(
        endpoint,
        headers=dict(request.headers),
        data=request.body
    )
    
    if response.status_code != 200:
        print(f"Error: HTTP {response.status_code}")
        print(f"Response: {response.text}")
        raise Exception(f"HTTP {response.status_code}")
    
    return response.json()

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: ./invoke_mcp.py <gateway_id> [tool_name] [transaction_amount] [region]")
        print("\nExample:")
        print("  ./invoke_mcp.py gateway-123 hello-world-tool___hello-world-tool 5000 us-east-1")
        print("  ./invoke_mcp.py gateway-123 hello-world-tool___hello-world-tool 15000 us-east-1  # Should be rejected")
        print("\nThis script:")
        print("  1. Lists available tools via MCP")
        print("  2. Calls the specified tool with transaction_amount")
        print("  3. Policy should reject if transaction_amount > 10000")
        sys.exit(1)
    
    gateway_id = sys.argv[1]
    tool_name = sys.argv[2] if len(sys.argv) > 2 else "hello-world-tool___hello-world-tool"
    transaction_amount = int(sys.argv[3]) if len(sys.argv) > 3 else 5000
    region = sys.argv[4] if len(sys.argv) > 4 else "us-east-1"
    
    invoke_gateway_mcp(gateway_id, tool_name, transaction_amount, region)
