terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  required_version = ">= 1.3.0"
}

provider "aws" {
  region = var.aws_region
}

# =====================================================
# 🔹 S3 - Bucket para plantillas de correo
# =====================================================
resource "aws_s3_bucket" "templates" {
  bucket = "${var.project_name}-templates"
}

# =====================================================
# 🔹 SQS - Colas de notificaciones y DLQ
# =====================================================
resource "aws_sqs_queue" "notifications_queue" {
  name = "${var.project_name}-notifications"
}

resource "aws_sqs_queue" "notifications_dlq" {
  name = "${var.project_name}-notifications-dlq"
}

# =====================================================
# 🔹 DynamoDB - Tabla para logs de notificaciones
# =====================================================
resource "aws_dynamodb_table" "notifications_logs" {
  name         = "${var.project_name}-logs"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }
}

# =====================================================
# 🔹 IAM Role y Policy para las Lambdas
# =====================================================

# Role para las Lambdas
resource "aws_iam_role" "lambda_role" {
  name = "${var.project_name}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# Policy con permisos necesarios
resource "aws_iam_policy" "lambda_policy" {
  name        = "${var.project_name}-lambda-policy"
  description = "Policy for Notification Service Lambdas"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      # Permisos para S3
      {
        Effect = "Allow",
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ],
        Resource = [
          aws_s3_bucket.templates.arn,
          "${aws_s3_bucket.templates.arn}/*"
        ]
      },
      # Permisos para SQS
      {
        Effect = "Allow",
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes"
        ],
        Resource = [
          aws_sqs_queue.notifications_queue.arn,
          aws_sqs_queue.notifications_dlq.arn
        ]
      },
      # Permisos para DynamoDB
      {
        Effect = "Allow",
        Action = [
          "dynamodb:PutItem",
          "dynamodb:GetItem"
        ],
        Resource = aws_dynamodb_table.notifications_logs.arn
      },
      # Permisos para enviar correos con SES
      {
        Effect = "Allow",
        Action = [
          "ses:SendEmail",
          "ses:SendRawEmail"
        ],
        Resource = "*"
      },
      # Permisos para CloudWatch Logs
      {
        Effect = "Allow",
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        Resource = "*"
      }
    ]
  })
}

# Adjuntar la policy al role
resource "aws_iam_role_policy_attachment" "lambda_role_attach" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_policy.arn
}
