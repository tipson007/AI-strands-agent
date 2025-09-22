provider "aws" {
  region = var.aws_region
  
  default_tags {
    tags = {
      Project     = "strands-bedrock"
      Environment = var.environment
      Owner       = "terraform"
      ManagedBy   = "terraform"
      Purpose     = "strands-agent-bedrock-integration"
    }
  }
}