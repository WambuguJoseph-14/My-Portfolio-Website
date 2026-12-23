# AWS Secrets Manager Configuration for Deployment
# Joseph Wambugu Portfolio - AWS Deployment Architecture

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "production"
  validation {
    condition     = contains(["production", "staging", "development"], var.environment)
    error_message = "Environment must be one of: production, staging, development."
  }
}

variable "amplify_app_id" {
  description = "AWS Amplify Application ID"
  type        = string
}

variable "github_token" {
  description = "GitHub personal access token for deployment (alternative to OIDC)"
  type        = string
  sensitive   = true
}

locals {
  secret_name_prefix = "joseph-wambugu-portfolio-${var.environment}"
  common_tags = {
    Environment   = var.environment
    Application   = "joseph-wambugu-portfolio"
    Owner         = "Joseph Wambugu"
    CostCenter    = "Portfolio-Website"
  }
}

# GitHub Token Secret (for fallback authentication)
resource "aws_secretsmanager_secret" "github_token" {
  name                    = "${local.secret_name_prefix}-github-token"
  description             = "GitHub personal access token for Amplify deployment fallback"
  recovery_window_in_days = 30
  tags                    = local.common_tags
}

resource "aws_secretsmanager_secret_version" "github_token" {
  secret_id = aws_secretsmanager_secret.github_token.id
  secret_string = jsonencode({
    github_token = var.github_token
    created_at   = timestamp()
    rotated      = false
  })
}

# AWS Credentials Secret (if not using OIDC)
resource "aws_secretsmanager_secret" "aws_credentials" {
  name                    = "${local.secret_name_prefix}-aws-credentials"
  description             = "AWS credentials for Amplify deployment fallback"
  recovery_window_in_days = 30
  tags                    = local.common_tags
}

# IAM Role ARN Secret
resource "aws_secretsmanager_secret" "iam_role_arn" {
  name                    = "${local.secret_name_prefix}-iam-role-arn"
  description             = "IAM role ARN for deployment"
  recovery_window_in_days = 0
  tags                    = local.common_tags
}

resource "aws_secretsmanager_secret_version" "iam_role_arn" {
  secret_id = aws_secretsmanager_secret.iam_role_arn.id
  secret_string = jsonencode({
    role_arn     = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/amplify-deployment-role-${var.environment}"
    region       = var.aws_region
    created_at   = timestamp()
    description  = "IAM role for Amplify deployment"
  })
}

# Amplify Configuration Secret
resource "aws_secretsmanager_secret" "amplify_config" {
  name                    = "${local.secret_name_prefix}-amplify-config"
  description             = "Amplify deployment configuration"
  recovery_window_in_days = 0
  tags                    = local.common_tags
}

resource "aws_secretsmanager_secret_version" "amplify_config" {
  secret_id = aws_secretsmanager_secret.amplify_config.id
  secret_string = jsonencode({
    amplify_app_id         = var.amplify_app_id
    cloudfront_distribution_id = ""
    hosted_zone_id         = ""
    region                 = var.aws_region
    created_at             = timestamp()
    rotated                = false
  })
}

# Rotation Configuration
resource "aws_secretsmanager_rotation_schedule" "github_token" {
  secret_id                 = aws_secretsmanager_secret.github_token.id
  rotation_lambda_arn       = aws_lambda_function.github_token_rotation.arn
  rotation_rules {
    automatically_after_days = 90
  }
}

resource "aws_secretsmanager_rotation_schedule" "aws_credentials" {
  secret_id                 = aws_secretsmanager_secret.aws_credentials.id
  rotation_lambda_arn       = aws_lambda_function.aws_credentials_rotation.arn
  rotation_rules {
    automatically_after_days = 90
  }
}

# Lambda Function for Secret Rotation
resource "aws_lambda_function" "github_token_rotation" {
  function_name = "${local.secret_name_prefix}-github-token-rotation"
  handler       = "index.handler"
  runtime       = "nodejs18.x"
  role          = aws_iam_role.secret_rotation_role.arn
  filename      = "lambda/github_token_rotation.zip"
  timeout       = 300
  tags          = local.common_tags
}

resource "aws_lambda_function" "aws_credentials_rotation" {
  function_name = "${local.secret_name_prefix}-aws-credentials-rotation"
  handler       = "index.handler"
  runtime       = "nodejs18.x"
  role          = aws_iam_role.secret_rotation_role.arn
  filename      = "lambda/aws_credentials_rotation.zip"
  timeout       = 300
  tags          = local.common_tags
}

# IAM Role for Secret Rotation Lambda
resource "aws_iam_role" "secret_rotation_role" {
  name = "${local.secret_name_prefix}-secret-rotation-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = local.common_tags
}

resource "aws_iam_policy" "secret_rotation_policy" {
  name        = "${local.secret_name_prefix}-secret-rotation-policy"
  description = "Policy for secret rotation Lambda functions"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "SecretsManagerReadWrite"
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:PutSecretValue",
          "secretsmanager:UpdateSecretVersionStage"
        ]
        Resource = [
          aws_secretsmanager_secret.github_token.arn,
          aws_secretsmanager_secret.aws_credentials.arn
        ]
      },
      {
        Sid    = "CloudWatchLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:log-group:/aws/lambda/${local.secret_name_prefix}-*"
      },
      {
        Sid    = "KMSDecrypt"
        Effect = "Allow"
        Action = [
          "kms:Decrypt"
        ]
        Resource = [
          aws_kms_key.secrets.arn
        ]
      }
    ]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "secret_rotation_policy" {
  role       = aws_iam_role.secret_rotation_role.name
  policy_arn = aws_iam_policy.secret_rotation_policy.arn
}

# KMS Key for Secret Encryption
resource "aws_kms_key" "secrets" {
  description             = "KMS key for portfolio secrets encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  tags                    = local.common_tags
}

resource "aws_kms_alias" "secrets" {
  name          = "alias/${local.secret_name_prefix}-secrets"
  target_key_id = aws_kms_key.secrets.key_id
}

# Outputs
output "secret_arns" {
  description = "ARNs of created secrets"
  value = {
    github_token      = aws_secretsmanager_secret.github_token.arn
    aws_credentials   = aws_secretsmanager_secret.aws_credentials.arn
    iam_role_arn      = aws_secretsmanager_secret.iam_role_arn.arn
    amplify_config    = aws_secretsmanager_secret.amplify_config.arn
  }
}

output "lambda_function_names" {
  description = "Names of rotation Lambda functions"
  value = {
    github_token      = aws_lambda_function.github_token_rotation.function_name
    aws_credentials   = aws_lambda_function.aws_credentials_rotation.function_name
  }
}

# Alternative: Simple secret configuration for development
resource "aws_secretsmanager_secret" "dev_secrets" {
  count                     = var.environment == "development" ? 1 : 0
  name                    = "${local.secret_name_prefix}-dev"
  description             = "Development environment secrets"
  recovery_window_in_days = 0
  tags                    = local.common_tags
}