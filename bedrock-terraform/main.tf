data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

data "aws_bedrock_foundation_models" "claude_models" {
  by_provider = "Anthropic"
}

resource "random_id" "suffix" {
  byte_length = 2
}

locals {
  strands_user_name = var.strands_user_name != "" ? var.strands_user_name : "${var.project_name}-strands-user"
  
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    Owner       = "terraform"
    ManagedBy   = "terraform"
    Purpose     = "strands-agent-bedrock-integration"
  }
}

resource "aws_iam_role" "bedrock_execution_role" {
  name = "${var.project_name}-bedrock-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "bedrock.amazonaws.com"
        }
      },
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
      }
    ]
  })

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-bedrock-role"
  })
}

resource "aws_iam_policy" "bedrock_model_access" {
  name        = "${var.project_name}-bedrock-model-access"
  description = "Policy for accessing Bedrock foundation models and inference profiles"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "bedrock:InvokeModel",
          "bedrock:InvokeModelWithResponseStream",
          "bedrock:ListFoundationModels",
          "bedrock:GetFoundationModel",
          "bedrock:GetModelInvocationLoggingConfiguration"
        ]
        Resource = [
          "arn:aws:bedrock:${data.aws_region.current.name}::foundation-model/*",
          "arn:aws:bedrock:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:inference-profile/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "bedrock:ListFoundationModels"
        ]
        Resource = "*"
      }
    ]
  })

  tags = local.common_tags
}

resource "aws_iam_policy" "bedrock_cloudwatch_access" {
  count = var.enable_bedrock_logging ? 1 : 0
  
  name        = "${var.project_name}-bedrock-cloudwatch-access"
  description = "Policy for Bedrock CloudWatch logging"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ]
        Resource = [
          "${aws_cloudwatch_log_group.bedrock_logs[0].arn}",
          "${aws_cloudwatch_log_group.bedrock_logs[0].arn}:*"
        ]
      }
    ]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "bedrock_model_access" {
  role       = aws_iam_role.bedrock_execution_role.name
  policy_arn = aws_iam_policy.bedrock_model_access.arn
}

resource "aws_iam_role_policy_attachment" "bedrock_cloudwatch_access" {
  count = var.enable_bedrock_logging ? 1 : 0
  
  role       = aws_iam_role.bedrock_execution_role.name
  policy_arn = aws_iam_policy.bedrock_cloudwatch_access[0].arn
}

resource "aws_iam_user" "strands_user" {
  count = var.create_strands_user ? 1 : 0
  
  name = local.strands_user_name
  path = "/"

  tags = merge(local.common_tags, {
    Name = local.strands_user_name
  })
}

resource "aws_iam_user_policy_attachment" "strands_bedrock_access" {
  count = var.create_strands_user ? 1 : 0
  
  user       = aws_iam_user.strands_user[0].name
  policy_arn = aws_iam_policy.bedrock_model_access.arn
}

resource "aws_iam_access_key" "strands_user_key" {
  count = var.create_strands_user ? 1 : 0
  
  user = aws_iam_user.strands_user[0].name
}

resource "aws_cloudwatch_log_group" "bedrock_logs" {
  count = var.enable_bedrock_logging ? 1 : 0
  
  name              = "/aws/bedrock/${var.project_name}"
  retention_in_days = var.log_retention_days

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-bedrock-logs"
  })
}

resource "aws_bedrock_model_invocation_logging_configuration" "strands_logging" {
  count = var.enable_bedrock_logging ? 1 : 0
  
  logging_config {
    embedding_data_delivery_enabled = true
    image_data_delivery_enabled     = true
    text_data_delivery_enabled      = true

    cloudwatch_config {
      log_group_name = aws_cloudwatch_log_group.bedrock_logs[0].name
      role_arn       = aws_iam_role.bedrock_execution_role.arn
    }
  }
}