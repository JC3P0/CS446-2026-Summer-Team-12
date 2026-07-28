output "app_url" {
  description = "Visit this URL to see the app once the environment health is Ready/Green (takes 5-10 min after apply)"
  value       = "http://${aws_elastic_beanstalk_environment.env.cname}"
}

output "dynamodb_table_name" {
  description = "The existing table this environment was pointed at (not created by Terraform)"
  value       = data.aws_dynamodb_table.paintings.name
}

output "s3_bucket_name" {
  description = "The existing image bucket this environment was pointed at (not created by Terraform)"
  value       = var.bucket_name
}
