# IAM Configuration for AWS Amplify Portfolio Deployment
# Joseph Wambugu Portfolio - AWS Deployment Architecture

variable "account_id" {
  description = "AWS Account ID where Amplify will be deployed"
  type        = string
}

variable "repository_name" {
  description = "GitHub repository name (format: owner/repo)"
  type        = string
  default     = "WambuguJoseph-14/My-Portfolio-Website"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "production"
  validation {
    condition     = contains(["production", "staging", "development"], var.environment)
    error_message = "Environment must be one of: production, staging, development."
  }
}

variable "cloudfront_distribution_id" {
  description = "CloudFront Distribution ID for cache invalidation"
  type        = string
  default     = ""
}

variable "hosted_zone_id" {
  description = "Route 53 Hosted Zone ID for DNS validation"
  type        = string
  default     = ""
}

locals {
  role_name_prefix = "amplify-${var.environment}"
  has_cloudfront_id = var.cloudfront_distribution_id != ""
  has_hosted_zone_id = var.hosted_zone_id != ""
  
  common_tags = {
    Environment   = var.environment
    Application   = "joseph-wambugu-portfolio"
    Owner         = "Joseph Wambugu"
    CostCenter    = "Portfolio-Website"
  }
}

# Amplify Deployment Role
resource "aws_iam_role" "amplify_deployment_role" {
  name = "${local.role_name_prefix}-deployment-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = "arn:aws:iam::${var.account_id}:oidc-provider/token.actions.githubusercontent.com"
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {
            "token.actions.githubusercontent.com:sub" = "repo:${var.repository_name}:*"
          }
        }
      },
      {
        Effect = "Allow"
        Principal = {
          Service = "amplify.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      },
      {
        Effect = "Allow"
        Principal = {
          Service = "cloudformation.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  description              = "IAM role for Amplify deployment with GitHub OIDC authentication"
  max_session_duration     = 3600
  tags                     = local.common_tags
}

# Amplify Deployment Policy
resource "aws_iam_role_policy" "amplify_deployment_policy" {
  name = "${local.role_name_prefix}-deployment-policy"
  role = aws_iam_role.amplify_deployment_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AmplifyFullAccess"
        Effect = "Allow"
        Action = [
          "amplify:*",
          "amplifybackuptools:*"
        ]
        Resource = [
          "arn:aws:amplify:*:*:apps/*",
          "arn:aws:amplify:*:*:apps/*/branches/*",
          "arn:aws:amplify:*:*:apps/*/deployments/*"
        ]
      },
      {
        Sid    = "CloudFrontInvalidation"
        Effect = "Allow"
        Action = [
          "cloudfront:CreateInvalidation",
          "cloudfront:GetInvalidation",
          "cloudfront:ListInvalidations"
        ]
        Resource = "*"
      },
      {
        Sid    = "S3DeploymentArtifacts"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::amplify-*",
          "arn:aws:s3:::amplify-*/*"
        ]
      },
      {
        Sid    = "Route53DNSValidation"
        Effect = "Allow"
        Action = [
          "route53:GetChange",
          "route53:ChangeResourceRecordSets",
          "route53:ListResourceRecordSets"
        ]
        Resource = [
          local.has_hosted_zone_id ? "arn:aws:route53:::hostedzone/${var.hosted_zone_id}" : "arn:aws:route53:::hostedzone/*",
          "arn:aws:route53:::change/*"
        ]
      },
      {
        Sid    = "ACMCertificateManagement"
        Effect = "Allow"
        Action = [
          "acm:DescribeCertificate",
          "acm:ListCertificates",
          "acm:AddTagsToCertificate",
          "acm:RemoveTagsFromCertificate"
        ]
        Resource = "*"
      },
      {
        Sid    = "IAMPassRole"
        Effect = "Allow"
        Action = [
          "iam:PassRole"
        ]
        Resource = "arn:aws:iam::*:role/amplify-*"
        Condition = {
          StringEquals = {
            "iam:PassedToService" = "amplify.amazonaws.com"
          }
        }
      },
      {
        Sid    = "S3BucketAccess"
        Effect = "Allow"
        Action = [
          "s3:GetBucketLocation",
          "s3:CreateBucket"
        ]
        Resource = "arn:aws:s3:::amplify-*"
      },
      {
        Sid    = "CloudWatchLogsAccess"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "arn:aws:logs:*:*:log-group:/aws/amplify/*"
      }
    ]
  })
}

# Amplify Read-Only Role
resource "aws_iam_role" "amplify_read_only_role" {
  name = "${local.role_name_prefix}-read-only-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = ["arn:aws:iam::${var.account_id}:root"]
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  description              = "Read-only IAM role for monitoring and debugging Amplify deployments"
  max_session_duration     = 43200
  tags                     = local.common_tags
}

# Amplify Read-Only Policy
resource "aws_iam_role_policy" "amplify_read_only_policy" {
  name = "${local.role_name_prefix}-read-only-policy"
  role = aws_iam_role.amplify_read_only_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AmplifyReadOnlyAccess"
        Effect = "Allow"
        Action = [
          "amplify:GetApp",
          "amplify:GetBranch",
          "amplify:GetDeployment",
          "amplify:ListApps",
          "amplify:ListBranches",
          "amplify:ListDeployments"
        ]
        Resource = "*"
      },
      {
        Sid    = "CloudWatchLogsReadOnly"
        Effect = "Allow"
        Action = [
          "logs:DescribeLogGroups",
          "logs:GetLogGroupFields",
          "logs:StartQuery",
          "logs:StopQuery",
          "logs:GetQueryResults",
          "logs:GetLogEvents",
          "logs:FilterLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:log-group:/aws/amplify/*"
      },
      {
        Sid    = "CloudFrontReadOnly"
        Effect = "Allow"
        Action = [
          "cloudfront:ListDistributions",
          "cloudfront:GetDistribution",
          "cloudfront:GetDistributionConfig"
        ]
        Resource = "*"
      },
      {
        Sid    = "Route53ReadOnly"
        Effect = "Allow"
        Action = [
          "route53:ListHostedZones",
          "route53:GetHostedZone",
          "route53:ListResourceRecordSets"
        ]
        Resource = "*"
      },
      {
        Sid    = "ACMReadOnly"
        Effect = "Allow"
        Action = [
          "acm:ListCertificates",
          "acm:DescribeCertificate"
        ]
        Resource = "*"
      },
      {
        Sid    = "S3ReadOnly"
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ]
        Resource = "arn:aws:s3:::amplify-*"
      },
      {
        Sid    = "CloudWatchReadOnly"
        Effect = "Allow"
        Action = [
          "cloudwatch:ListMetrics",
          "cloudwatch:GetMetricData",
          "cloudwatch:DescribeAlarms"
        ]
        Resource = "*"
      }
    ]
  })
}

# CloudFront Invalidation Policy (separate for least privilege)
resource "aws_iam_policy" "cloudfront_invalidation_policy" {
  name        = "${local.role_name_prefix}-cloudfront-invalidation-policy"
  description = "Policy for CloudFront cache invalidation with distribution-specific permissions"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CloudFrontInvalidationSpecificDistribution"
        Effect = "Allow"
        Action = [
          "cloudfront:CreateInvalidation",
          "cloudfront:GetInvalidation",
          "cloudfront:ListInvalidations"
        ]
        Resource = [
          local.has_cloudfront_id ? "arn:aws:cloudfront::${var.account_id}:distribution/${var.cloudfront_distribution_id}" : "arn:aws:cloudfront::${var.account_id}:distribution/*"
        ]
      },
      {
        Sid    = "CloudFrontReadOnly"
        Effect = "Allow"
        Action = [
          "cloudfront:ListDistributions",
          "cloudfront:GetDistribution"
        ]
        Resource = "*"
      }
    ]
  })

  tags = local.common_tags
}

# Route 53 DNS Validation Policy (separate for least privilege)
resource "aws_iam_policy" "route53_dns_validation_policy" {
  name        = "${local.role_name_prefix}-route53-dns-validation-policy"
  description = "Policy for Route 53 DNS validation for ACM certificates"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Route53DNSValidationForACM"
        Effect = "Allow"
        Action = [
          "route53:GetChange",
          "route53:ChangeResourceRecordSets",
          "route53:ListResourceRecordSets"
        ]
        Resource = [
          local.has_hosted_zone_id ? "arn:aws:route53:::hostedzone/${var.hosted_zone_id}" : "arn:aws:route53:::hostedzone/*",
          "arn:aws:route53:::change/*"
        ]
      },
      {
        Sid    = "Route53ReadOnlyForDNS"
        Effect = "Allow"
        Action = [
          "route53:ListHostedZones",
          "route53:GetHostedZone",
          "route53:GetTrafficPolicyInstance",
          "route53:ListTrafficPolicyInstances"
        ]
        Resource = "*"
      }
    ]
  })

  tags = local.common_tags
}

# CloudWatch Monitoring Policy (separate for organization)
resource "aws_iam_policy" "cloudwatch_monitoring_policy" {
  name        = "${local.role_name_prefix}-cloudwatch-monitoring-policy"
  description = "Policy for CloudWatch monitoring and logging access"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CloudWatchLogsReadOnly"
        Effect = "Allow"
        Action = [
          "logs:DescribeLogGroups",
          "logs:GetLogGroupFields",
          "logs:StartQuery",
          "logs:StopQuery",
          "logs:GetQueryResults",
          "logs:GetLogEvents",
          "logs:FilterLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:log-group:/aws/amplify/*"
      },
      {
        Sid    = "CloudWatchMetricsReadOnly"
        Effect = "Allow"
        Action = [
          "cloudwatch:ListMetrics",
          "cloudwatch:GetMetricData",
          "cloudwatch:GetMetricStatistics",
          "cloudwatch:DescribeAlarms",
          "cloudwatch:DescribeAlarmsForMetric"
        ]
        Resource = "*"
      },
      {
        Sid    = "CloudWatchEventsReadOnly"
        Effect = "Allow"
        Action = [
          "events:ListRules",
          "events:DescribeRule",
          "events:ListTargetsByRule"
        ]
        Resource = "*"
      },
      {
        Sid    = "CloudWatchDashboardsReadOnly"
        Effect = "Allow"
        Action = [
          "cloudwatch:ListDashboards",
          "cloudwatch:GetDashboard"
        ]
        Resource = "*"
      },
      {
        Sid    = "CloudWatchAlarms"
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricAlarm",
          "cloudwatch:DeleteAlarms",
          "cloudwatch:EnableAlarmActions",
          "cloudwatch:DisableAlarmActions"
        ]
        Resource = "arn:aws:cloudwatch:*:*:alarm:Amplify-*"
      }
    ]
  })

  tags = local.common_tags
}

# Outputs
output "amplify_deployment_role_arn" {
  description = "ARN of the Amplify Deployment Role"
  value       = aws_iam_role.amplify_deployment_role.arn
}

output "amplify_deployment_role_name" {
  description = "Name of the Amplify Deployment Role"
  value       = aws_iam_role.amplify_deployment_role.name
}

output "amplify_read_only_role_arn" {
  description = "ARN of the Amplify Read-Only Role"
  value       = aws_iam_role.amplify_read_only_role.arn
}

output "amplify_read_only_role_name" {
  description = "Name of the Amplify Read-Only Role"
  value       = aws_iam_role.amplify_read_only_role.name
}

output "cloudfront_invalidation_policy_arn" {
  description = "ARN of the CloudFront Invalidatin Policy"
  value       = aws_iam_policy.cloudfront_invalidation_policy.arn
}

output "route53_dns_validation_policy_arn" {
  description = "ARN of the Route 53 DNS Validation Policy"
  value       = aws_iam_policy.route53_dns_validation_policy.arn
}

output "cloudwatch_monitoring_policy_arn" {
  description = "ARN of the CloudWatch Monitoring Policy"
  value       = aws_iam_policy.cloudwatch_monitoring_policy.arn
}