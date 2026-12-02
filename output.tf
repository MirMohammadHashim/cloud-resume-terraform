output "table_name" {
  value = aws_dynamodb_table.counter.name
}

output "table_arn" {
  value = aws_dynamodb_table.counter.arn
}
output "api_url" {
  value = aws_apigatewayv2_api.api.api_endpoint
}
output "distribution_id" {
  value = aws_cloudfront_distribution.site.id
}