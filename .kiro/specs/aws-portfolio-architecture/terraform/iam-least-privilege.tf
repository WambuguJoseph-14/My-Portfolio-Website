# Complete IAM Least-Privilege Configuration for Amplify Portfolio
# This module implements all least-privilege controls for the portfolio deployment

variable "environment" {
  description = "Deployment environment (production/staging/development)"
  type        = string
  default     = "production"
}

variable "account_id" {
  description = "AWS Account ID"
  type        = string
}

variable "region" {
  description = "AWS Region"
  type        = string
  default     = "us-east-1"
}

variable "app_name" {
  description = "Application name"
  type        = string
  default     = "portfolio"
}

variable "domain_name" {
  description = "Primary domain name"
  type        = string
  default     = "josephwambugu.com"
}

variable "staging_domain_name" {
  description = "Staging domain name"
  type        = string
  default     = "staging.josephwambugu.com"
}

# Amplify App ID (create or import)
resource "aws_amplify_app" "portfolio" {
  name      = "${var.app_name}-${var.environment}"
  repository = "https://github.com/WambuguJoseph-14/My-Portfolio-Website"
  platform   = "WEB"

  build_spec = <<BUILD_SPEC
version: 1
frontend:
  phases:
    preBuild:
      commands:
        - npm ci
    build:
      commands:
        - npm run build
  artifacts:
    baseDirectory: dist
    files:
      - '**/*'
  cache:
    paths:
      - node_modules/**/*
BUILD_SPEC

  tags = {
    Name        = "${var.app_name}-${var.environment}"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# S3 Bucket for Artifacts
resource "aws_s3_bucket" "artifacts" {
  bucket = "amplify-${var.app_name}-${var.environment}-${var.account_id}"

  tags = {
    Name        = "amplify-artifacts-${var.environment}"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# S3 Bucket Versioning
resource "aws_s3_bucket_versioning" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  versioning_configuration {
    status = "Enabled"
  }
}

# S3 Bucket Public Access Block
resource "aws_s3_bucket_public_access_block" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# S3 Bucket Server-Side Encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
  }
}

# CloudFront Origin Access Identity
resource "aws_cloudfront_origin_access_identity" "oai" {
  comment = "OAI for ${var.app_name} ${var.environment} deployment"
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "primary" {
  name = var.domain_name
}

resource "aws_route53_zone" "staging" {
  name = var.staging_domain_name
}

# ACM Certificate
resource "aws_acm_certificate" "portfolio" {
  domain_name       = var.domain_name
  validation_method = "DNS"

  subject_alternative_names = [
    "*.${var.domain_name}",
    var.staging_domain_name,
    "*.${var.staging_domain_name}"
  ]

  options {
    certificate_transparency_logging_preference = "ENABLED"
  }
}

# CloudFront Distribution
resource "aws_cloudfront_distribution" "portfolio" {
  origin {
    domain_name              = aws_s3_bucket.artifacts.bucket_regional_domain_name
    origin_id                = "s3-${aws_s3_bucket.artifacts.id}"
    origin_access_identity   = aws_cloudfront_origin_access_identity.oai.cloudfront_access_identity_path
  }

  enabled             = true
  is_ipv6_enabled     = true
  comment             = "${var.app_name} ${var.environment} distribution"
  default_root_object = "index.html"

  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "s3-${aws_s3_bucket.artifacts.id}"

    forwarded_values {
      query_string = true
      headers      = ["Origin"]

      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
    compress               = true
  }

  price_class = "PriceClass_100"

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate.portfolio.arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2019"
  }

  tags = {
    Name        = "${var.app_name}-${var.environment}-distribution"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# IAM Role for Deployment
resource "aws_iam_role" "deployment" {
  name = "amplify-${var.environment}-deployment-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "GitHubActionsOIDC"
        Effect = "Allow"
        Action = "sts:AssumeRoleWithWebIdentity"
        Principal = {
          Federated = "arn:aws:iam::${var.account_id}:oidc-provider/token.actions.githubusercontent.com"
        }
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {
            "token.actions.githubusercontent.com:sub" = [
              "repo:WambuguJoseph-14/My-Portfolio-Website:ref:refs/heads/${var.environment}",
              "repo:WambuguJoseph-14/My-Portfolio-Website:ref:refs/heads/main"
            ]
          }
        }
      }
    ]
  })

  tags = {
    Name        = "amplify-${var.environment}-deployment-role"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# IAM Role for Read-Only Monitoring
resource "aws_iam_role" "monitoring" {
  name = "amplify-${var.environment}-read-only-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "AllowIAMRole"
        Effect = "Allow"
        Action = "sts:AssumeRole"
        Principal = {
          AWS = "arn:aws:iam::${var.account_id}:root"
        }
        Condition = {
          Bool = {
            "aws:MultiFactorAuthPresent" = "true"
          }
        }
      }
    ]
  })

  tags = {
    Name        = "amplify-${var.environment}-read-only-role"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Permission Boundary
resource "aws_iam_policy" "permission_boundary" {
  name = "permission-boundary-${var.app_name}-${var.environment}"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "AllowAllIAMActionsWithinBoundary"
        Effect = "Allow"
        Action = [
          "iam:CreateRole",
          "iam:DeleteRole",
          "iam:PutRolePolicy",
          "iam:DeleteRolePolicy",
          "iam:ListRolePolicies",
          "iam:GetRolePolicy",
          "iam:ListAttachedRolePolicies",
          "iam:GetRole",
          "iam:ListRoles",
          "iam:PassRole",
          "iam:UpdateAssumeRolePolicy"
        ]
        Resource = [
          "arn:aws:iam::${var.account_id}:role/amplify-*",
          "arn:aws:iam::${var.account_id}:role/*-deployment-role",
          "arn:aws:iam::${var.account_id}:role/*-read-only-role"
        ]
        Condition = {
          StringEquals = {
            "iam:PermissionBoundary" = "arn:aws:iam::${var.account_id}:policy/permission-boundary-${var.app_name}-${var.environment}"
          }
        }
      },
      {
        Sid = "DenyHighRiskIAMActions"
        Effect = "Deny"
        Action = [
          "iam:CreateUser",
          "iam:DeleteUser",
          "iam:CreateAccessKey",
          "iam:DeleteAccessKey"
        ]
        Resource = "*"
      },
      {
        Sid = "DenyProductionRoleModification"
        Effect = "Deny"
        Action = [
          "iam:UpdateAssumeRolePolicy",
          "iam:PutRolePolicy",
          "iam:AttachRolePolicy"
        ]
        Resource = [
          "arn:aws:iam::${var.account_id}:role/amplify-production-*",
          "arn:aws:iam::${var.account_id}:role/amplify-prod-*"
        ]
      }
    ]
  })

  tags = {
    Name        = "permission-boundary-${var.app_name}-${var.environment}"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Attach Permission Boundary to Roles
resource "aws_iam_role_policy_attachment" "deployment_boundary" {
  role       = aws_iam_role.deployment.name
  policy_arn = aws_iam_policy.permission_boundary.arn
}

resource "aws_iam_role_policy_attachment" "monitoring_boundary" {
  role       = aws_iam_role.monitoring.name
  policy_arn = aws_iam_policy.permission_boundary.arn
}

# Deployment Policy
resource "aws_iam_policy" "deployment_policy" {
  name = "amplify-${var.environment}-deployment-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "AmplifyDeployment"
        Effect = "Allow"
        Action = [
          "amplify:CreateDeployment",
          "amplify:GetApp",
          "amplify:GetBranch",
          "amplify:StartDeployment"
        ]
        Resource = [
          "arn:aws:amplify:${var.region}:${var.account_id}:apps/${aws_amplify_app.portfolio.id}",
          "arn:aws:amplify:${var.region}:${var.account_id}:apps/${aws_amplify_app.portfolio.id}/branches/${var.environment}"
        ]
      },
      {
        Sid = "S3ArtifactAccess"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::${aws_s3_bucket.artifacts.id}",
          "arn:aws:s3:::${aws_s3_bucket.artifacts.id}/*"
        ]
      },
      {
        Sid = "CloudFrontInvalidation"
        Effect = "Allow"
        Action = [
          "cloudfront:CreateInvalidation",
          "cloudfront:GetInvalidation"
        ]
        Resource = "arn:aws:cloudfront::${var.account_id}:distribution/${aws_cloudfront_distribution.portfolio.id}"
      },
      {
        Sid = "Route53DNSValidation"
        Effect = "Allow"
        Action = [
          "route53:ChangeResourceRecordSets",
          "route53:GetChange",
          "route53:GetHostedZone"
        ]
        Resource = [
          "arn:aws:route53:::hostedzone/${aws_route53_zone.primary.id}",
          "arn:aws:route53:::hostedzone/${aws_route53_zone.staging.id}",
          "arn:aws:route53:::change/*"
        ]
      },
      {
        Sid = "ACMRead"
        Effect = "Allow"
        Action = [
          "acm:DescribeCertificate",
          "acm:GetCertificate",
          "acm:ListCertificates"
        ]
        Resource = [
          "arn:aws:acm:${var.region}:${var.account_id}:certificate/*"
        ]
      },
      {
        Sid = "CloudWatchLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups"
        ]
        Resource = [
          "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/amplify/${aws_amplify_app.portfolio.id}/*",
          "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/amplify/${aws_amplify_app.portfolio.id}:log-stream:*"
        ]
      },
      {
        Sid = "IAMPassRole"
        Effect = "Allow"
        Action = [
          "iam:PassRole"
        ]
        Resource = "arn:aws:iam::${var.account_id}:role/amplify-${var.environment}-role"
        Condition = {
          StringEquals = {
            "iam:PassedToService" = "amplify.amazonaws.com"
          }
        }
      }
    ]
  })

  tags = {
    Name        = "amplify-${var.environment}-deployment-policy"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Monitoring Policy
resource "aws_iam_policy" "monitoring_policy" {
  name = "amplify-${var.environment}-monitoring-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "AmplifyReadOnly"
        Effect = "Allow"
        Action = [
          "amplify:GetApp",
          "amplify:GetBranch",
          "amplify:ListApps",
          "amplify:ListBranches"
        ]
        Resource = [
          "arn:aws:amplify:${var.region}:${var.account_id}:apps/${aws_amplify_app.portfolio.id}",
          "arn:aws:amplify:${var.region}:${var.account_id}:apps/${aws_amplify_app.portfolio.id}/branches/*"
        ]
      },
      {
        Sid = "CloudWatchLogsReadOnly"
        Effect = "Allow"
        Action = [
          "logs:DescribeLogGroups",
          "logs:GetLogEvents",
          "logs:FilterLogEvents"
        ]
        Resource = [
          "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/amplify/${aws_amplify_app.portfolio.id}/*",
          "arn:aws:logs:${var.region}:${var.account_id}:log-group:/aws/amplify/${aws_amplify_app.portfolio.id}:log-stream:*"
        ]
      },
      {
        Sid = "CloudFrontReadOnly"
        Effect = "Allow"
        Action = [
          "cloudfront:GetDistribution",
          "cloudfront:ListDistributions"
        ]
        Resource = [
          "arn:aws:cloudfront::${var.account_id}:distribution/${aws_cloudfront_distribution.portfolio.id}"
        ]
      },
      {
        Sid = "S3ReadOnly"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::${aws_s3_bucket.artifacts.id}",
          "arn:aws:s3:::${aws_s3_bucket.artifacts.id}/*"
        ]
      }
    ]
  })

  tags = {
    Name        = "amplify-${var.environment}-monitoring-policy"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Attach Policies to Roles
resource "aws_iam_role_policy_attachment" "deployment_policy" {
  role       = aws_iam_role.deployment.name
  policy_arn = aws_iam_policy.deployment_policy.arn
}

resource "aws_iam_role_policy_attachment" "monitoring_policy" {
  role       = aws_iam_role.monitoring.name
  policy_arn = aws_iam_policy.monitoring_policy.arn
}

# Outputs
output "amplify_app_id" {
  value = aws_amplify_app.portfolio.id
}

output "artifact_bucket_name" {
  value = aws_s3_bucket.artifacts.id
}

output "cloudfront_distribution_id" {
  value = aws_cloudfront_distribution.portfolio.id
}

output "cloudfront_distribution_domain" {
  value = aws_cloudfront_distribution.portfolio.domain_name
}

output "deployment_role_arn" {
  value = aws_iam_role.deployment.arn
}

output "monitoring_role_arn" {
  value = aws_iam_role.monitoring.arn
}

output "hosted_zone_id" {
  value = aws_route53_zone.primary.id
}

output "acm_certificate_arn" {
  value = aws_acm_certificate.portfolio.arn
}