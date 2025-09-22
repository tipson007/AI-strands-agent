# AWS Cost Optimization Chatbot with Strands AI

A production-ready Terraform infrastructure that deploys an AWS cost optimization chatbot using the Strands Agent Builder framework. This project combines AWS Lambda, API Gateway, and Amazon Bedrock to create an intelligent assistant for AWS service discovery and cost analysis.

## What This Project Does

This platform provides an AI-powered chatbot that helps with AWS cost optimization through:

1. **Smart Chat Interface** - Conversational AI using Claude 3.5 Sonnet for natural language interactions
2. **AWS Service Discovery** - Automated inspection and analysis of your AWS environment
3. **Cost Optimization Guidance** - AI-driven recommendations for optimizing AWS costs

The infrastructure uses the Strands Agent Builder framework for advanced AI capabilities with tool-based interactions.

## Architecture Overview

```
Web Interface → API Gateway → Lambda Function → AWS Bedrock (Claude 3.5 Sonnet)
                     ↓              ↓                      ↓
              CloudWatch Logs  Strands Agent        AI Processing
                     ↓              ↓                      ↓
                Monitoring    Tool Functions      Cost Analysis
```

**Core Components:**
- Single Lambda function with Strands Agent integration
- API Gateway with two endpoints (/chat and /inspect)
- Private VPC with Bedrock VPC endpoints for secure communication
- Automated dependency packaging for Strands framework
- Professional web interface for chatbot interaction

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) v1.0+
- [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) configured with appropriate permissions
- Access to AWS Bedrock service in eu-west-1 region
- Python 3.11+ for local development

## Lambda Function Overview

### Cost Optimization Chatbot (`POST /chat` and `POST /inspect`)

**Purpose**: AI-powered AWS cost optimization assistant using Strands Agent Builder

**Chat Endpoint Input**: `{"message": "How can I optimize my EC2 costs?"}`
**Chat Endpoint Output**: JSON with Claude's intelligent response and recommendations

**Inspect Endpoint Input**: `{}` (no parameters required)
**Inspect Endpoint Output**: JSON with current AWS services analysis

**Key Features**:
- Strands Agent Builder framework integration
- Tool-based architecture with @tool decorators
- AWS service discovery and cost analysis
- Claude 3.5 Sonnet model for intelligent responses
- Automated dependency packaging via Terraform

## Technical Implementation

### Infrastructure Components

**Lambda Function**:
- Runtime: Python 3.11
- Memory: 1GB (optimized for Strands framework)
- Timeout: 5 minutes
- Dependencies: Automated packaging via Terraform null_resource
- Framework: Strands Agent Builder with tool decorators

**API Gateway**:
- Type: REST API (Regional)
- Endpoints: /chat and /inspect
- CORS: Fully configured for web applications
- Region: EU-West-1 (Ireland)

**Security**:
- IAM roles with Bedrock access
- Least privilege permissions
- VPC security groups for network isolation
- Private VPC endpoints for Bedrock communication

**Monitoring**:
- CloudWatch log groups
- Built-in Lambda metrics
- Configurable log retention

## File Structure

```
terraform-agentic-AI/
├── README.md                  # This documentation
├── terraform/
│   ├── main.tf               # VPC and networking infrastructure  
│   ├── lambda.tf             # Lambda function with dependency automation
│   ├── variables.tf          # Input variables
│   └── outputs.tf            # Deployment outputs
├── lambda_functions/
│   ├── handler.py            # Strands Agent chatbot implementation
│   └── requirements.txt      # Python dependencies (strands-agent-builder, boto3)
└── aws-chatbot.html          # Professional web interface
```

## Quick Start

### 1. Clone and Navigate

```bash
git clone <this-repo-url>
cd terraform-agentic-AI/terraform
```

### 2. Deploy Infrastructure

```bash
# Initialize Terraform with required providers
terraform init

# Review the deployment plan (52 resources will be created)
terraform plan

# Deploy the infrastructure
terraform apply
```

The deployment includes:
- VPC with private subnets and Bedrock endpoints
- Lambda function with automated Strands dependency installation
- API Gateway with /chat and /inspect endpoints
- All necessary IAM roles and security groups

### 3. Test the Deployment

After deployment, get the API URL and test the endpoints:

```bash
# Get API URL from Terraform output
API_URL=$(terraform output -raw api_gateway_url)

# Test the chat endpoint
curl -X POST "$API_URL/chat" \
  -H "Content-Type: application/json" \
  -d '{"message": "How can I optimize my AWS EC2 costs?"}'

# Test the AWS inspection endpoint
curl -X POST "$API_URL/inspect" \
  -H "Content-Type: application/json" \
  -d '{}'
```

### 4. Use the Web Interface

Open the `aws-chatbot.html` file in your browser and update the API URL to start chatting with your AI assistant.

### 5. Strands Framework Integration

The Lambda function automatically includes the Strands Agent Builder framework:

```python
from strands.agent_builder import Agent, tool
from strands.models.bedrock import BedrockModel

@tool
def inspect_aws_services():
    """Inspect and analyze AWS services for cost optimization."""
    # Your AWS inspection logic here
```

## Configuration

The deployment uses these default settings:

| Component | Setting | Value |
|-----------|---------|-------|
| AWS Region | Target region | eu-west-1 (Ireland) |
| Lambda Runtime | Python version | 3.11 |
| Lambda Memory | Memory allocation | 1024 MB |
| Lambda Timeout | Execution timeout | 300 seconds |
| VPC CIDR | Network range | 10.0.0.0/16 |
| Bedrock Model | AI model | claude-3-5-sonnet-20241022-v2:0 |

You can customize these settings by modifying the variables in `terraform/variables.tf`.

## Key Features

### Strands Agent Builder Integration
- Advanced AI framework with tool-based architecture
- @tool decorators for AWS service functions
- Intelligent conversation management
- Automated dependency packaging via Terraform

### Production Security
- Private VPC networking with Bedrock VPC endpoints
- IAM roles with least privilege access
- Security groups restricting network access to HTTPS only
- All communication encrypted in transit

### Serverless Architecture
- Pay-per-use Lambda pricing model
- Automatic scaling based on demand
- No server management required
- Built-in high availability

### Cost Optimization Focus
- AWS service discovery and analysis
- AI-driven cost optimization recommendations
- Interactive chat interface for guidance
- Professional web interface included

## Use Cases

**AWS Cost Optimization**: Get AI-powered recommendations for reducing AWS costs across services

**Infrastructure Analysis**: Automatically discover and analyze your AWS environment

**Interactive Support**: Chat-based interface for getting AWS guidance and best practices

**Developer Tools**: Integrate cost optimization intelligence into existing applications

**Training and Education**: Learn AWS cost optimization through interactive AI conversations

## API Endpoints

| Endpoint | Method | Purpose | Input Example |
|----------|--------|---------|---------------|
| `/chat` | POST | AI chatbot for cost optimization | `{"message": "How to optimize EC2 costs?"}` |
| `/inspect` | POST | AWS service discovery and analysis | `{}` (no parameters needed) |

Both endpoints return JSON responses with AI-generated insights and recommendations.

## Deployment Outputs

After running `terraform apply`, you'll get these important outputs:

- **API Gateway URL**: Base URL for your chatbot endpoints
- **Lambda Function Name**: Name of the deployed function
- **VPC Information**: Subnet IDs and security group details for troubleshooting

## Dependency Management

The Terraform configuration automatically handles Python dependencies:

1. **Automated Installation**: A null_resource triggers `pip3 install` during deployment
2. **Requirements Tracking**: Changes to `requirements.txt` trigger re-installation
3. **Strands Framework**: Automatically installs strands-agent-builder and dependencies
4. **No Manual Steps**: Everything is handled by Terraform

## Monitoring and Troubleshooting

### CloudWatch Logs
- Lambda function logs: `/aws/lambda/cost-optimization-chatbot`
- API Gateway logs: Available in CloudWatch console
- All errors and execution details captured

### Common Issues

**Dependency Installation Fails**:
- Check that `requirements.txt` exists in `lambda_functions/` directory
- Verify pip3 is available in the build environment
- Review CloudWatch logs for installation errors

**Bedrock Access Denied**:
- Ensure your AWS account has Bedrock access enabled
- Verify the Claude 3.5 Sonnet model is available in eu-west-1
- Check IAM permissions for Bedrock service

**API Gateway Errors**:
- Verify Lambda function is deployed successfully
- Check CloudWatch logs for function execution errors
- Ensure CORS is properly configured for web requests

**Strands Import Errors**:
- Confirm the null_resource dependency installation completed
- Check that strands-agent-builder is in requirements.txt
- Review Lambda function environment for missing dependencies

## Customization

### Modify the AI Assistant

Edit `lambda_functions/handler.py` to customize:
- Add new @tool functions for different AWS services
- Modify the conversation prompts and behavior
- Add additional AWS cost optimization logic
- Integrate with other AWS APIs

### Update Dependencies

Modify `lambda_functions/requirements.txt` to:
- Add new Python packages
- Update Strands framework version
- Include additional AWS SDKs

The null_resource will automatically reinstall dependencies when you run `terraform apply`.

### Change AWS Region

To deploy in a different region:
1. Update the region in `terraform/variables.tf`
2. Ensure Bedrock and Claude 3.5 Sonnet are available in that region
3. Run `terraform plan` and `terraform apply`

## Next Steps

1. **Deploy the Infrastructure**: Run `terraform apply` to create all AWS resources
2. **Test the Endpoints**: Use curl or the web interface to verify functionality
3. **Customize the Assistant**: Modify the handler code for your specific use cases
4. **Monitor Usage**: Check CloudWatch logs and metrics for performance insights
5. **Scale as Needed**: Adjust Lambda memory and timeout based on actual usage

This implementation provides a solid foundation for an AI-powered AWS cost optimization chatbot using modern infrastructure as code practices and the advanced Strands Agent Builder framework.
