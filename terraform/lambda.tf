# 🔹 Lambda Function
resource "aws_lambda_function" "send_notification" {
  function_name = "${var.project_name}-lambda"
  role          = aws_iam_role.lambda_role.arn
  handler       = "sendNotification.handler"
  runtime       = "nodejs20.x"

  filename         = "${path.module}/../dist/sendNotification.zip"
  source_code_hash = filebase64sha256("${path.module}/../dist/sendNotification.zip")

  environment {
    variables = {
      S3_BUCKET_NAME       = aws_s3_bucket.templates.bucket
      DYNAMODB_TABLE_NAME  = aws_dynamodb_table.notifications_logs.name
      SQS_QUEUE_URL        = aws_sqs_queue.notifications_queue.id
    }
  }
}

# 🔹 Permitir que SQS invoque la Lambda
resource "aws_lambda_event_source_mapping" "sqs_to_lambda" {
  event_source_arn = aws_sqs_queue.notifications_queue.arn
  function_name    = aws_lambda_function.send_notification.arn
  batch_size       = 5
  enabled          = true
}
