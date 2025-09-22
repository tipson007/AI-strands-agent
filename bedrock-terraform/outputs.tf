# Terraform Outputs for Strands Bedrock Integration
# These outputs provide key information for Strands CLI configuration

# Basic Information
output "aws_region" {
  description = "AWS region where Bedrock resources are created"
  value       = data.aws_region.current.name
}

output "account_id" {
  description = "AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "project_name" {
  description = "Project name used for resource naming"
  value       = var.project_name
}

# VPC Information
output "vpc_id" {
  description = "ID of the VPC for private Bedrock access"
  value       = aws_vpc.bedrock_vpc.id
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = [aws_subnet.private_subnet_a.id, aws_subnet.private_subnet_b.id]
}

output "bedrock_endpoint_dns_names" {
  description = "DNS names for Bedrock VPC endpoints"
  value = {
    bedrock_runtime = aws_vpc_endpoint.bedrock_runtime.dns_entry[0]["dns_name"]
    bedrock         = aws_vpc_endpoint.bedrock.dns_entry[0]["dns_name"]
  }
}

# IAM Resources
output "bedrock_role_arn" {
  description = "ARN of the Bedrock execution role"
  value       = aws_iam_role.bedrock_execution_role.arn
}

output "strands_user_name" {
  description = "Name of the IAM user for Strands CLI"
  value       = var.create_strands_user ? aws_iam_user.strands_user[0].name : null
}

output "strands_access_key_id" {
  description = "Access key ID for Strands user (use for AWS_ACCESS_KEY_ID)"
  value       = var.create_strands_user ? aws_iam_access_key.strands_user_key[0].id : null
}

output "strands_secret_access_key" {
  description = "Secret access key for Strands user (use for AWS_SECRET_ACCESS_KEY)"
  value       = var.create_strands_user ? aws_iam_access_key.strands_user_key[0].secret : null
  sensitive   = true
}

# Bedrock Models
output "available_claude_models" {
  description = "Available Claude models in this region"
  value = [
    for model in data.aws_bedrock_foundation_models.claude_models.model_summaries :
    {
      model_id   = model.model_id
      model_name = model.model_name
    }
  ]
}

output "recommended_claude_model" {
  description = "Recommended Claude model for Strands integration"
  value       = var.bedrock_model_id
}

# Monitoring
output "cloudwatch_log_group" {
  description = "CloudWatch log group for Bedrock model invocations"
  value       = var.enable_bedrock_logging ? aws_cloudwatch_log_group.bedrock_logs[0].name : null
}

# Strands Configuration
output "strands_environment_setup" {
  description = "Environment variables for Strands CLI setup"
  value = var.create_strands_user ? {
    AWS_ACCESS_KEY_ID     = aws_iam_access_key.strands_user_key[0].id
    AWS_SECRET_ACCESS_KEY = aws_iam_access_key.strands_user_key[0].secret
    AWS_DEFAULT_REGION    = data.aws_region.current.name
    STRANDS_MODEL_ID      = var.bedrock_model_id
  } : null
  sensitive = true
}

# Lambda Function Information
output "lambda_function" {
  description = "Information about deployed Lambda function"
  value = {
    function_name = aws_lambda_function.bedrock_function.function_name
    function_arn  = aws_lambda_function.bedrock_function.arn
  }
}

# API Gateway Information
output "api_gateway_info" {
  description = "API Gateway endpoints and information"
  value = {
    api_id      = aws_api_gateway_rest_api.aws_inspector_api.id
    api_name    = aws_api_gateway_rest_api.aws_inspector_api.name
    base_url    = "https://${aws_api_gateway_rest_api.aws_inspector_api.id}.execute-api.${data.aws_region.current.name}.amazonaws.com/${var.environment}"
    endpoints = {
      smart_chat    = "POST /chat"
      aws_inspector = "POST /inspect"
    }
  }
}

output "api_usage_examples" {
  description = "Example API calls for testing"
  value = {
    smart_chat = {
      url = "https://${aws_api_gateway_rest_api.aws_inspector_api.id}.execute-api.${data.aws_region.current.name}.amazonaws.com/${var.environment}/chat"
      method = "POST"
      body = jsonencode({
        message = "Hello, how can you help me with AWS optimization?"
        session_id = "my-session-123"
      })
    }
    aws_inspector = {
      url = "https://${aws_api_gateway_rest_api.aws_inspector_api.id}.execute-api.${data.aws_region.current.name}.amazonaws.com/${var.environment}/inspect"
      method = "POST"
      body = jsonencode({})
    }
  }
}

# Summary of Strands Configuration for Copy/Paste
output "strands_setup_summary" {
  description = "Instructions for setting up Strands CLI with this infrastructure"
  value = <<-EOT
    
    Strands CLI Setup Instructions:
    ================================
    
    1. Install Strands Agent Builder:
       pipx install strands-agents-builder
    
    2. Configure AWS credentials:
       export AWS_ACCESS_KEY_ID="${var.create_strands_user ? aws_iam_access_key.strands_user_key[0].id : "REPLACE_WITH_ACCESS_KEY"}"
       export AWS_SECRET_ACCESS_KEY="${var.create_strands_user ? "HIDDEN_FOR_SECURITY" : "REPLACE_WITH_SECRET_KEY"}"
       export AWS_DEFAULT_REGION="${data.aws_region.current.name}"
    
    3. Set Strands environment variables:
       export STRANDS_MODEL_ID="${var.bedrock_model_id}"
       export STRANDS_SYSTEM_PROMPT="You are a helpful AI assistant."
    
    4. Test the setup:
       strands "What is 2+2?"
    
    5. Use your custom tools:
       cd strands/
       python main.py
    
    Note: Your secret access key is marked as sensitive.
    Use: terraform output -raw strands_secret_access_key
  EOT
}

# Infrastructure Summary
output "infrastructure_summary" {
  description = "Summary of deployed Bedrock infrastructure"
  value = {
    vpc_created             = true
    bedrock_endpoints_ready = true
    iam_configured         = true
    logging_enabled        = var.enable_bedrock_logging
    estimated_monthly_cost = "$5-10 USD (light usage)"
    architecture_type      = "Private VPC with Bedrock Integration"
    models_available       = length(data.aws_bedrock_foundation_models.claude_models.model_summaries)
    primary_model          = var.bedrock_model_id
    security_level         = "Private VPC with VPC Endpoints"
  }
}