output "api_gateway_url" {
  value = "${aws_apigatewayv2_api.insight_api.api_endpoint}/prod"
}

output "lambda_function_name" {
  value = aws_lambda_function.insight.function_name
}

output "github_actions_role_arn" {
  value = aws_iam_role.github_actions.arn
}

output "ecr_repository_url" {
  value = aws_ecr_repository.docker_repo.repository_url
}
