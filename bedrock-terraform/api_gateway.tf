resource "aws_api_gateway_rest_api" "aws_inspector_api" {
  name        = "${var.project_name}-aws-inspector-api"
  description = "API Gateway for AWS Inspector AI consultant"

  endpoint_configuration {
    types = ["REGIONAL"]
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-aws-inspector-api"
  })
}

resource "aws_api_gateway_resource" "chat" {
  rest_api_id = aws_api_gateway_rest_api.aws_inspector_api.id
  parent_id   = aws_api_gateway_rest_api.aws_inspector_api.root_resource_id
  path_part   = "chat"
}

resource "aws_api_gateway_resource" "inspect" {
  rest_api_id = aws_api_gateway_rest_api.aws_inspector_api.id
  parent_id   = aws_api_gateway_rest_api.aws_inspector_api.root_resource_id
  path_part   = "inspect"
}

resource "aws_api_gateway_method" "chat_post" {
  rest_api_id   = aws_api_gateway_rest_api.aws_inspector_api.id
  resource_id   = aws_api_gateway_resource.chat.id
  http_method   = "POST"
  authorization = "NONE"
}

resource "aws_api_gateway_method" "inspect_post" {
  rest_api_id   = aws_api_gateway_rest_api.aws_inspector_api.id
  resource_id   = aws_api_gateway_resource.inspect.id
  http_method   = "POST"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "chat_lambda" {
  rest_api_id = aws_api_gateway_rest_api.aws_inspector_api.id
  resource_id = aws_api_gateway_resource.chat.id
  http_method = aws_api_gateway_method.chat_post.http_method

  integration_http_method = "POST"
  type                   = "AWS_PROXY"
  uri                    = aws_lambda_function.bedrock_function.invoke_arn
}

resource "aws_api_gateway_integration" "inspect_lambda" {
  rest_api_id = aws_api_gateway_rest_api.aws_inspector_api.id
  resource_id = aws_api_gateway_resource.inspect.id
  http_method = aws_api_gateway_method.inspect_post.http_method

  integration_http_method = "POST"
  type                   = "AWS_PROXY"
  uri                    = aws_lambda_function.bedrock_function.invoke_arn
}

resource "aws_api_gateway_method" "chat_options" {
  rest_api_id   = aws_api_gateway_rest_api.aws_inspector_api.id
  resource_id   = aws_api_gateway_resource.chat.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_method" "inspect_options" {
  rest_api_id   = aws_api_gateway_rest_api.aws_inspector_api.id
  resource_id   = aws_api_gateway_resource.inspect.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "chat_cors" {
  rest_api_id = aws_api_gateway_rest_api.aws_inspector_api.id
  resource_id = aws_api_gateway_resource.chat.id
  http_method = aws_api_gateway_method.chat_options.http_method
  type        = "MOCK"

  request_templates = {
    "application/json" = "{\"statusCode\": 200}"
  }
}

resource "aws_api_gateway_integration" "inspect_cors" {
  rest_api_id = aws_api_gateway_rest_api.aws_inspector_api.id
  resource_id = aws_api_gateway_resource.inspect.id
  http_method = aws_api_gateway_method.inspect_options.http_method
  type        = "MOCK"

  request_templates = {
    "application/json" = "{\"statusCode\": 200}"
  }
}

resource "aws_api_gateway_method_response" "chat_cors" {
  rest_api_id = aws_api_gateway_rest_api.aws_inspector_api.id
  resource_id = aws_api_gateway_resource.chat.id
  http_method = aws_api_gateway_method.chat_options.http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_method_response" "inspect_cors" {
  rest_api_id = aws_api_gateway_rest_api.aws_inspector_api.id
  resource_id = aws_api_gateway_resource.inspect.id
  http_method = aws_api_gateway_method.inspect_options.http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_integration_response" "chat_cors" {
  rest_api_id = aws_api_gateway_rest_api.aws_inspector_api.id
  resource_id = aws_api_gateway_resource.chat.id
  http_method = aws_api_gateway_method.chat_options.http_method
  status_code = aws_api_gateway_method_response.chat_cors.status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "method.response.header.Access-Control-Allow-Methods" = "'POST,OPTIONS'"
    "method.response.header.Access-Control-Allow-Origin"  = "'*'"
  }
}

resource "aws_api_gateway_integration_response" "inspect_cors" {
  rest_api_id = aws_api_gateway_rest_api.aws_inspector_api.id
  resource_id = aws_api_gateway_resource.inspect.id
  http_method = aws_api_gateway_method.inspect_options.http_method
  status_code = aws_api_gateway_method_response.inspect_cors.status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "method.response.header.Access-Control-Allow-Methods" = "'POST,OPTIONS'"
    "method.response.header.Access-Control-Allow-Origin"  = "'*'"
  }
}

resource "aws_lambda_permission" "allow_api_gateway" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.bedrock_function.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.aws_inspector_api.execution_arn}/*/*"
}

resource "aws_api_gateway_deployment" "aws_inspector_deployment" {
  depends_on = [
    aws_api_gateway_integration.chat_lambda,
    aws_api_gateway_integration.inspect_lambda,
    aws_api_gateway_integration.chat_cors,
    aws_api_gateway_integration.inspect_cors
  ]

  rest_api_id = aws_api_gateway_rest_api.aws_inspector_api.id

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "aws_inspector_stage" {
  stage_name    = var.environment
  rest_api_id   = aws_api_gateway_rest_api.aws_inspector_api.id
  deployment_id = aws_api_gateway_deployment.aws_inspector_deployment.id

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-stage"
  })
}