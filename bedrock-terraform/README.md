# Strands Agent Deployment Instructions

## Step-by-Step Setup Guide

### 1. Prerequisites Check
```bash
# Check if you have the required tools
terraform --version    # Should be >= 1.0
aws --version          # Should be >= 2.0
pipx list              # Should show strands-agents-builder
```

### 2. Configure AWS Region for Bedrock
Bedrock is only available in specific regions. Use one of these:
- `us-east-1` (Virginia) - Recommended, has all models
- `us-west-2` (Oregon) - Good alternative
- `eu-west-1` (Ireland) - Limited model selection

```bash
# Update your AWS region for Bedrock
export AWS_DEFAULT_REGION=us-east-1
aws configure set region us-east-1
```

### 3. Deploy Bedrock Infrastructure
```bash
cd bedrock-terraform

# Initialize Terraform
terraform init

# Plan the deployment
terraform plan

# Apply the configuration
terraform apply
```

### 4. Configure Strands with New Credentials
```bash
# Get the outputs from Terraform
terraform output strands_access_key_id
terraform output -raw strands_secret_access_key

# Set environment variables for Strands
export AWS_ACCESS_KEY_ID=$(terraform output -raw strands_access_key_id)
export AWS_SECRET_ACCESS_KEY=$(terraform output -raw strands_secret_access_key)
export AWS_DEFAULT_REGION=us-east-1
```

### 5. Test Bedrock Connectivity
```bash
# Test with AWS CLI
aws bedrock list-foundation-models --region us-east-1

# Test specific Claude model
aws bedrock get-foundation-model \
  --model-identifier anthropic.claude-3-sonnet-20240229-v1:0 \
  --region us-east-1
```

### 6. Test Strands with Bedrock
```bash
# Ensure Strands is in PATH
export PATH="$HOME/.local/bin:$PATH"

# Test basic functionality
strands "What is 2+2?"

# Test with custom model configuration
strands --model-provider bedrock \
        --model-config '{"model_id": "anthropic.claude-3-sonnet-20240229-v1:0"}' \
        "Explain quantum computing in simple terms"
```

### 7. Run the Bedrock Test Script
```bash
cd ../strands
python3 bedrock_test.py
```

## Configuration Files

### main.tf
- Creates IAM roles and policies for Bedrock access
- Sets up CloudWatch logging for model invocations  
- Creates dedicated IAM user for Strands application
- Configures model access permissions

### vpc.tf
- Sets up private VPC for secure Bedrock access
- Creates VPC endpoints for private connectivity
- Configures subnets and routing for isolated access
- Security groups for endpoint access control

### terraform.tfvars
- Configurable variables for region and naming
- Environment-specific settings
- Project naming conventions

## Troubleshooting

### Error: "bedrock command not found"
Your AWS CLI version is too old. Update with:
```bash
# macOS
brew install awscli

# Or download from AWS
curl "https://awscli.amazonaws.com/AWSCLIV2.pkg" -o "AWSCLIV2.pkg"
sudo installer -pkg AWSCLIV2.pkg -target /
```

### Error: "Access Denied" when listing models
1. Check if you're in a supported region
2. Verify IAM permissions are applied
3. Wait a few minutes for permissions to propagate

### Error: "Model not found"
Some models require explicit enablement in the AWS console:
1. Go to AWS Bedrock console
2. Navigate to "Model access"
3. Enable Claude models manually

### Error: "VPC endpoint connection failed"
1. Check security group rules allow port 443
2. Verify subnets have proper routing
3. Ensure private DNS is enabled on endpoints

## Terraform Outputs

After successful deployment, you'll see:
- `strands_access_key_id`: AWS access key for Strands
- `strands_secret_access_key`: AWS secret key (sensitive)
- `available_claude_models`: List of available models
- `bedrock_role_arn`: IAM role ARN for advanced configurations
- `vpc_id`: VPC ID for private deployment

## Cost Considerations

This setup includes:
- **VPC endpoints**: ~$0.01/hour each (2 endpoints)
- **NAT Gateway**: ~$0.045/hour + data transfer
- **Bedrock model calls**: Variable based on usage
- **CloudWatch logs**: Minimal for basic logging

Estimated monthly cost: $30-50 for light development usage.

## Security Notes

- IAM user has minimal required permissions
- VPC endpoints ensure traffic stays within AWS
- CloudWatch logging enabled for audit trails
- Private subnets isolate Bedrock traffic

## Next Steps

1. Test all functionality with the provided scripts
2. Customize the IAM policies for your specific needs  
3. Set up monitoring and alerting via CloudWatch
4. Consider using IAM roles instead of access keys for production

## Cleanup

To remove all resources:
```bash
terraform destroy
```

This will remove all created AWS resources and stop billing.