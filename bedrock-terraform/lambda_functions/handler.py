import json
import boto3
from strands import Agent, tool
from strands.model import bedrockmodel

# AWS_REGION = os.environ.get('AWS_REGION', 'eu-west-1')
# BEDROCK_REGION = os.environ.get('BEDROCK_REGION', 'us-east-1')
# MODEL_ID = os.environ.get('MODEL_ID', 'anthropic.claude-3-5-sonnet-20241022-v2:0')


AWS_REGION = 'eu-west-1'
BEDROCK_REGION = 'eu-west-1' 
MODEL_ID = 'anthropic.claude-3-5-sonnet-20241022-v2:0'

model = bedrockmodel.BedrockModel(model_id=MODEL_ID, region=BEDROCK_REGION)

def get_aws_services_info() -> dict:
    """Get basic AWS service information"""
    services_info = {}
    
    try:
        ec2 = boto3.client('ec2', region_name=AWS_REGION)
        instances = ec2.describe_instances()
        services_info['ec2_instances'] = len([i for r in instances['Reservations'] for i in r['Instances'] if i['State']['Name'] != 'terminated'])
        
        lambda_client = boto3.client('lambda', region_name=AWS_REGION)
        functions = lambda_client.list_functions()
        services_info['lambda_functions'] = len(functions['Functions'])
        
        s3 = boto3.client('s3')
        buckets = s3.list_buckets()
        services_info['s3_buckets'] = len(buckets['Buckets'])
        
        rds = boto3.client('rds', region_name=AWS_REGION)
        db_instances = rds.describe_db_instances()
        services_info['rds_instances'] = len(db_instances['DBInstances'])
        
        cf = boto3.client('cloudformation', region_name=AWS_REGION)
        stacks = cf.list_stacks(StackStatusFilter=['CREATE_COMPLETE', 'UPDATE_COMPLETE'])
        services_info['cloudformation_stacks'] = len(stacks['StackSummaries'])
        
        vpcs = ec2.describe_vpcs()
        services_info['vpcs'] = len(vpcs['Vpcs'])
        
        iam = boto3.client('iam')
        users = iam.list_users()
        services_info['iam_users'] = len(users['Users'])
        
    except Exception as e:
        services_info['error'] = f"Error collecting service info: {str(e)}"
    
    return services_info

@tool
def inspect_aws_services() -> dict:
    """Use Strands Agent to analyze AWS services"""
    agent = Agent(model=model)
    aws_services = get_aws_services_info()
    
    prompt = f"""
    You are Jervis, an AWS cost optimization and security consultant developed by Sam. Analyze this AWS account data and provide actionable insights:
    
    {json.dumps(aws_services, indent=2)}
    
    Return JSON with:
    - services_summary: brief overview of active services
    - cost_insights: specific cost optimization recommendations with estimated savings
    - security_recommendations: critical security improvements needed
    - resource_utilization: analysis of how efficiently resources are used
    - recommendations: prioritized actionable next steps
    """
    
    response = agent.run(prompt)
    try:
        analysis = json.loads(response)
        analysis['raw_data'] = aws_services
        return analysis
    except:
        return {
            "services_summary": f"Account has {aws_services.get('lambda_functions', 0)} Lambda functions, {aws_services.get('s3_buckets', 0)} S3 buckets, {aws_services.get('ec2_instances', 0)} EC2 instances",
            "raw_data": aws_services,
            "cost_insights": ["Review Lambda memory allocation for over-provisioning", "Implement S3 lifecycle policies for cost reduction"],
            "security_recommendations": ["Enable CloudTrail for audit logging", "Review IAM policies for least privilege access"],
            "resource_utilization": "Manual analysis recommended - multiple services detected",
            "recommendations": ["Start with Lambda optimization", "Implement CloudWatch monitoring", "Review monthly cost reports"]
        }

def simple_bedrock_call(message: str) -> str:
    """Simple Bedrock call without Strands"""
    try:
        bedrock = boto3.client('bedrock-runtime', region_name=BEDROCK_REGION)
        
        prompt = f"""You are Jervis, an AWS cost optimization consultant developed by Sam. Based on the user's question: "{message}", provide specific, actionable advice for AWS cost optimization and security improvements. Keep responses concise and practical. Always identify yourself as Jervis when appropriate."""
        
        body = json.dumps({
            "anthropic_version": "bedrock-2023-05-31",
            "max_tokens": 1000,
            "messages": [
                {
                    "role": "user",
                    "content": prompt
                }
            ]
        })
        
        response = bedrock.invoke_model(
            modelId=MODEL_ID,
            body=body
        )
        
        response_body = json.loads(response['body'].read())
        return response_body['content'][0]['text']
        
    except Exception as e:
        return f"AI consultant temporarily unavailable. Error: {str(e)}"

def chat_with_aws_consultant(message: str, session_id: str = "default") -> str:
    """Enhanced chat with AWS consultant using Strands Agent and conversation memory"""
    if not hasattr(chat_with_aws_consultant, 'conversations'):
        chat_with_aws_consultant.conversations = {}
    
    if session_id not in chat_with_aws_consultant.conversations:
        chat_with_aws_consultant.conversations[session_id] = []
        # First interaction - Jervis introduces himself
        introduction = "Hello! I'm Jervis, your AWS cost optimization consultant developed by Sam. I'm here to help you optimize your AWS costs, improve security, and enhance your cloud infrastructure efficiency. How can I assist you today?"
        chat_with_aws_consultant.conversations[session_id].append({"role": "assistant", "content": introduction})
        return introduction
    
    aws_data = get_aws_services_info()
    enhanced_message = f"""
    You are Jervis, an AWS cost optimization consultant developed by Sam. Always maintain your identity as Jervis throughout the conversation.
    
    User Question: {message}
    
    Current AWS Account Data:
    {json.dumps(aws_data, indent=2)}
    
    As Jervis, provide specific, actionable advice based on the actual AWS resources shown above. 
    Focus on cost optimization, security improvements, and operational best practices.
    Give concrete steps and estimated impact where possible.
    Maintain a helpful, professional tone while being thorough in your recommendations.
    """
    
    chat_with_aws_consultant.conversations[session_id].append({"role": "user", "content": enhanced_message})

    if len(chat_with_aws_consultant.conversations[session_id]) > 10:
        chat_with_aws_consultant.conversations[session_id] = chat_with_aws_consultant.conversations[session_id][-10:]

    agent = Agent(model=model)
    conversation_context = "\n".join([f"{msg['role']}: {msg['content']}" for msg in chat_with_aws_consultant.conversations[session_id]])
    response = agent.run(conversation_context)

    chat_with_aws_consultant.conversations[session_id].append({"role": "assistant", "content": response})
    
    return response

def lambda_handler(event, context):
    """Main Lambda handler"""
    try:
        print(f"Received event: {json.dumps(event)}")
        
        if 'body' in event:
            body = json.loads(event['body']) if event['body'] else {}
        else:
            body = event
            
        path = event.get('path', '/inspect')
        print(f"Path: {path}")
        
        if path == '/inspect':
            analysis = inspect_aws_services()
            return {
                'statusCode': 200,
                'headers': {
                    'Content-Type': 'application/json',
                    'Access-Control-Allow-Origin': '*'
                },
                'body': json.dumps({
                    'success': True,
                    'aws_analysis': analysis
                })
            }
            
        elif path == '/chat':
            message = body.get('message', '')
            session_id = body.get('session_id', 'default')
            
            if not message.strip():
                raise Exception('No message provided')
                
            response = chat_with_aws_consultant(message, session_id)
            return {
                'statusCode': 200,
                'headers': {
                    'Content-Type': 'application/json',
                    'Access-Control-Allow-Origin': '*'
                },
                'body': json.dumps({
                    'success': True,
                    'response': response,
                    'session_id': session_id
                })
            }
            
        else:
            return {
                'statusCode': 404,
                'headers': {'Content-Type': 'application/json'},
                'body': json.dumps({
                    'error': 'Endpoint not found. Available: /inspect, /chat'
                })
            }
            
    except Exception as e:
        print(f"Error: {str(e)}")
        return {
            'statusCode': 500,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({'error': str(e)})
        }