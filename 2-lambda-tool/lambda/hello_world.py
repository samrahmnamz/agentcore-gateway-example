def handler(event, context):
    message = event.get('message', 'Hello World from AgentCore Gateway Tool!')
    transaction_amount = event.get('transaction_amount', 0)
    print(f"Message: {message}")
    print(f"Transaction Amount: {transaction_amount}")
    
    return {
        "statusCode": 200,
        "body": {
            "message": message,
            "transaction_amount": transaction_amount,
            "event": event
        }
    }
