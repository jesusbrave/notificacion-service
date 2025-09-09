output "s3_bucket_name" {
  value = aws_s3_bucket.templates.bucket
}

output "sqs_notifications_url" {
  value = aws_sqs_queue.notifications_queue.id
}

output "sqs_dlq_url" {
  value = aws_sqs_queue.notifications_dlq.id
}

output "dynamodb_table_name" {
  value = aws_dynamodb_table.notifications_logs.name
}


output "lambda_role_arn" {
  value = aws_iam_role.lambda_role.arn
}
