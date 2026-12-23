# IAM Permission Boundary for Amplify
# Defines maximum permissions that can be granted to IAM roles

variable "account_id" {
  description = "AWS Account ID"
  type        = string
}

variable "amplify_app_id" {
  description = "Amplify App ID"
  type        = string
}

variable "cloudfront_distribution_id" {
  description = "CloudFront Distribution ID"
  type        = string
}

variable "hosted_zone_id" {
  description = "Route 53 Hosted Zone ID"
  type        = string
}

variable "staging_hosted_zone_id" {
  description = "Route 53 Staging Hosted Zone ID"
  type        = string
  default     = ""
}

variable "artifact_bucket_name" {
  description = "S3 artifact bucket name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for VPC-based access"
  type        = string
  default     = ""
}

variable "oai_id" {
  description = "CloudFront Origin Access Identity ID"
  type        = string
  default     = ""
}

resource "aws_iam_policy" "permission_boundary" {
  name        = "permission-boundary-amplify"
  description = "Permission boundary for Amplify deployment roles"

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
            "iam:PermissionBoundary" = "arn:aws:iam::${var.account_id}:policy/permission-boundary-amplify"
          }
        }
      },
      {
        Sid = "AllowACMActionsWithDomainRestriction"
        Effect = "Allow"
        Action = [
          "acm:RequestCertificate",
          "acm:DescribeCertificate",
          "acm:GetCertificate",
          "acm:DeleteCertificate",
          "acm:AddTagsToCertificate",
          "acm:RemoveTagsFromCertificate",
          "acm:ResendValidationEmail",
          "acm:ListCertificates"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "acm:DomainName" = [
              "josephwambugu.com",
              "*.josephwambugu.com",
              "staging.josephwambugu.com",
              "*.staging.josephwambugu.com"
            ]
          }
        }
      },
      {
        Sid = "AllowS3ActionsWithBucketPrefix"
        Effect = "Allow"
        Action = [
          "s3:CreateBucket",
          "s3:DeleteBucket",
          "s3:PutBucketVersioning",
          "s3:GetBucketVersioning",
          "s3:PutBucketPublicAccessBlock",
          "s3:GetBucketPublicAccessBlock",
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::amplify-${var.amplify_app_id}-*",
          "arn:aws:s3:::amplify-${var.amplify_app_id}-*/*",
          "arn:aws:s3:::amplify-${var.account_id}-*",
          "arn:aws:s3:::amplify-${var.account_id}-*/*",
          "arn:aws:s3:::amplify-artifacts-*",
          "arn:aws:s3:::amplify-artifacts-*/*"
        ]
      },
      {
        Sid = "AllowCloudFrontActionsWithDistributionRestriction"
        Effect = "Allow"
        Action = [
          "cloudfront:CreateDistribution",
          "cloudfront:DeleteDistribution",
          "cloudfront:UpdateDistribution",
          "cloudfront:GetDistribution",
          "cloudfront:ListDistributions",
          "cloudfront:CreateInvalidation",
          "cloudfront:GetInvalidation",
          "cloudfront:ListInvalidations"
        ]
        Resource = [
          "arn:aws:cloudfront::${var.account_id}:distribution/${var.cloudfront_distribution_id}",
          "arn:aws:cloudfront::${var.account_id}:distribution/amplify-*"
        ]
      },
      {
        Sid = "AllowRoute53ActionsWithHostedZoneRestriction"
        Effect = "Allow"
        Action = [
          "route53:CreateHostedZone",
          "route53:DeleteHostedZone",
          "route53:ChangeResourceRecordSets",
          "route53:GetChange",
          "route53:GetHostedZone",
          "route53:ListHostedZones",
          "route53:ListResourceRecordSets",
          "route53:GetHealthCheck",
          "route53:ListHealthChecks"
        ]
        Resource = [
          "arn:aws:route53:::hostedzone/${var.hosted_zone_id}",
          "arn:aws:route53:::hostedzone/${var.staging_hosted_zone_id}",
          "arn:aws:route53:::hostedzone/amplify-*",
          "arn:aws:route53:::change/*"
        ]
      },
      {
        Sid = "AllowCloudWatchActions"
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricAlarm",
          "cloudwatch:DeleteAlarms",
          "cloudwatch:DescribeAlarms",
          "cloudwatch:ListMetrics",
          "cloudwatch:GetMetricData",
          "logs:CreateLogGroup",
          "logs:DeleteLogGroup",
          "logs:PutRetentionPolicy",
          "logs:CreateLogStream",
          "logs:DeleteLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:FilterLogEvents"
        ]
        Resource = [
          "arn:aws:cloudwatch:us-east-1:${var.account_id}:alarm:*",
          "arn:aws:cloudwatch:us-east-1:${var.account_id}:metric:*",
          "arn:aws:logs:us-east-1:${var.account_id}:log-group:/aws/amplify/*",
          "arn:aws:logs:us-east-1:${var.account_id}:log-group:/aws/cloudfront/*",
          "arn:aws:logs:us-east-1:${var.account_id}:log-group:/aws/route53/*"
        ]
      },
      {
        Sid = "AllowSTSSessionWithDuration"
        Effect = "Allow"
        Action = [
          "sts:AssumeRole",
          "sts:AssumeRoleWithSAML",
          "sts:AssumeRoleWithWebIdentity"
        ]
        Resource = [
          "arn:aws:iam::${var.account_id}:role/amplify-*",
          "arn:aws:iam::${var.account_id}:role/*-deployment-role",
          "arn:aws:iam::${var.account_id}:role/*-read-only-role"
        ]
        Condition = {
          NumericLessThanOrEqual = {
            "sts:DurationSeconds" = 7200
          }
          NumericGreaterThanOrEqual = {
            "sts:DurationSeconds" = 3600
          }
        }
      },
      {
        Sid = "AllowIAMListButNotCreateDelete"
        Effect = "Allow"
        Action = [
          "iam:ListUsers",
          "iam:ListGroups",
          "iam:ListPolicies",
          "iam:ListRoles",
          "iam:GetUser",
          "iam:GetGroup",
          "iam:GetPolicy",
          "iam:GetRole"
        ]
        Resource = "*"
      },
      {
        Sid = "DenyHighRiskIAMActions"
        Effect = "Deny"
        Action = [
          "iam:CreateUser",
          "iam:DeleteUser",
          "iam:CreateGroup",
          "iam:DeleteGroup",
          "iam:CreatePolicy",
          "iam:DeletePolicy",
          "iam:CreateRole",
          "iam:DeleteRole",
          "iam:UpdateAssumeRolePolicy",
          "iam:UpdateLoginProfile",
          "iam:CreateAccessKey",
          "iam:DeleteAccessKey",
          "iam:AttachUserPolicy",
          "iam:DetachUserPolicy",
          "iam:AttachRolePolicy",
          "iam:DetachRolePolicy",
          "iam:PutUserPolicy",
          "iam:DeleteUserPolicy",
          "iam:PutGroupPolicy",
          "iam:DeleteGroupPolicy",
          "iam:PutRolePolicy",
          "iam:DeleteRolePolicy"
        ]
        Resource = "*"
      },
      {
        Sid = "DenyWildcardActions"
        Effect = "Deny"
        Action = [
          "*"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "iam:PassedToService" = [
              "ec2.amazonaws.com",
              "ecs.amazonaws.com",
              "eks.amazonaws.com",
              "lambda.amazonaws.com"
            ]
          }
        }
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
    Name        = "permission-boundary-amplify"
    ManagedBy   = "Terraform"
  }
}