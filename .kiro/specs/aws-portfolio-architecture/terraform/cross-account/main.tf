# Terraform module for AWS cross-account access configuration
# Comment: This module is configured for single-account architecture
# Uncomment and modify sections as needed for multi-account setup

# ============================================================================
# SINGLE-ACCOUNT ARCHITECTURE (CURRENT IMPLEMENTATION)
# ============================================================================

# IAM Group for Portfolio Administrators
resource "aws_iam_group" "portfolio_admin" {
  name = "PortfolioAdmins"
  path = "/portfolio/"

  tags = {
    Name        = "Portfolio Administrators"
    Environment = var.environment
    Project     = "Joseph Wambugu Portfolio"
  }
}

# Attach administrator policy to the group
resource "aws_iam_group_policy_attachment" "portfolio_admin_administrator" {
  group      = aws_iam_group.portfolio_admin.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# ============================================================================
# CROSS-ACCOUNT ACCESS (FOR FUTURE MULTI-ACCOUNT SETUP)
# ============================================================================

# IAM Role for Cross-Account Access (Target Account - Where resources are deployed)
resource "aws_iam_role" "cross_account_deployment" {
  count = var.enable_cross_account ? 1 : 0

  name = "CrossAccountDeploymentRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.source_account_id}:root"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "sts:ExternalId" = var.external_id
          }
        }
      }
    ]
  })

  tags = {
    Name        = "Cross-Account Deployment Role"
    Environment = var.environment
    Project     = "Joseph Wambugu Portfolio"
  }
}

# Policy for cross-account deployment operations
resource "aws_iam_role_policy" "cross_account_deployment_policy" {
  count = var.enable_cross_account ? 1 : 0

  name = "CrossAccountDeploymentPolicy"
  role = aws_iam_role.cross_account_deployment[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AmplifyDeployment"
        Effect = "Allow"
        Action = [
          "amplify:CreateApp",
          "amplify:DeleteApp",
          "amplify:UpdateApp",
          "amplify:GetApp",
          "amplify:CreateBranch",
          "amplify:DeleteBranch",
          "amplify:UpdateBranch",
          "amplify:GetBranch",
          "amplify:CreateDeployment",
          "amplify:GetDeployment"
        ]
        Resource = "*"
      },
      {
        Sid    = "S3BucketAccess"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket",
          "s3:DeleteObject"
        ]
        Resource = [
          "arn:aws:s3:::amplify-*",
          "arn:aws:s3:::amplify-*/*"
        ]
      },
      {
        Sid    = "CloudFrontInvalidate"
        Effect = "Allow"
        Action = [
          "cloudfront:CreateInvalidation",
          "cloudfront:GetInvalidation"
        ]
        Resource = "*"
      },
      {
        Sid    = "ACMAccess"
        Effect = "Allow"
        Action = [
          "acm:DescribeCertificate",
          "acm:GetCertificate",
          "acm:ListCertificates",
          "acm:RequestCertificate"
        ]
        Resource = "*"
      },
      {
        Sid    = "Route53Access"
        Effect = "Allow"
        Action = [
          "route53:ChangeResourceRecordSets",
          "route53:GetChange",
          "route53:GetHostedZone"
        ]
        Resource = [
          "arn:aws:route53:::hostedzone/*",
          "arn:aws:route53:::change/*"
        ]
      },
      {
        Sid    = "CloudWatchLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups"
        ]
        Resource = [
          "arn:aws:logs:*:${var.target_account_id}:log-group:/aws/amplify/*",
          "arn:aws:logs:*:${var.target_account_id}:log-group:/aws/amplify/*:log-stream:*"
        ]
      }
    ]
  })
}

# IAM Role for Monitoring/Auditing (Auditing Account)
resource "aws_iam_role" "cross_account_monitoring" {
  count = var.enable_cross_account ? 1 : 0

  name = "CrossAccountMonitoringRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.audit_account_id}:root"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name        = "Cross-Account Monitoring Role"
    Environment = var.environment
    Project     = "Joseph Wambugu Portfolio"
  }
}

# Policy for cross-account monitoring access
resource "aws_iam_role_policy" "cross_account_monitoring_policy" {
  count = var.enable_cross_account ? 1 : 0

  name = "CrossAccountMonitoringPolicy"
  role = aws_iam_role.cross_account_monitoring[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CloudWatchLogsRead"
        Effect = "Allow"
        Action = [
          "logs:DescribeLogGroups",
          "logs:GetLogGroupFields",
          "logs:StartQuery",
          "logs:StopQuery",
          "logs:GetQueryResults",
          "logs:GetLogEvent"
        ]
        Resource = [
          "arn:aws:logs:*:${var.target_account_id}:log-group:/aws/amplify/*",
          "arn:aws:logs:*:${var.target_account_id}:log-group:/aws/amplify/*:log-stream:*"
        ]
      },
      {
        Sid    = "CloudWatchMetricsRead"
        Effect = "Allow"
        Action = [
          "cloudwatch:DescribeAlarms",
          "cloudwatch:GetMetricData",
          "cloudwatch:ListMetrics"
        ]
        Resource = "*"
      },
      {
        Sid    = "CloudFrontRead"
        Effect = "Allow"
        Action = [
          "cloudfront:ListDistributions",
          "cloudfront:GetDistribution",
          "cloudfront:GetDistributionConfig"
        ]
        Resource = "*"
      },
      {
        Sid    = "IAMRead"
        Effect = "Allow"
        Action = [
          "iam:ListRoles",
          "iam:ListPolicies",
          "iam:GetRole",
          "iam:GetPolicy"
        ]
        Resource = "*"
      }
    ]
  })
}

# ============================================================================
# AWS ORGANIZATIONS CONFIGURATION
# ============================================================================

# Service Control Policy for Portfolio Account
resource "aws_organizations_policy" "portfolio_scp" {
  count = var.enable_organizations ? 1 : 0

  name = "PortfolioServiceControlPolicy"
  description = "Service control policy for portfolio account"
  type = "SERVICE_CONTROL_POLICY"

  content = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowAmplifyAndCloudFront"
        Effect = "Allow"
        Action = [
          "amplify:*",
          "cloudfront:*",
          "s3:*",
          "acm:*",
          "route53:*",
          "cloudwatch:*",
          "logs:*"
        ]
        Resource = "*"
      },
      {
        Sid    = "DenyRegionsExceptAllowed"
        Effect = "Deny"
        Action = [
          "*"
        ]
        Resource = "*"
        Condition = {
          StringNotEquals = {
            "aws:RequestedRegion" = var.allowed_regions
          }
        }
      }
    ]
  })

  tags = {
    Name        = "Portfolio SCP"
    Environment = var.environment
  }
}

# Organizational Unit for Environment Separation
resource "aws_organizations_organizational_unit" "portfolio_ou" {
  count = var.enable_organizations ? 1 : 0

  name      = "Portfolio"
  parent_id = var.parent_ou_id
}

# ============================================================================
# OUTPUTS
# ============================================================================

output "portfolio_admin_group_arn" {
  description = "ARN of the Portfolio Administrators IAM group"
  value       = aws_iam_group.portfolio_admin.arn
}

output "portfolio_admin_group_name" {
  description = "Name of the Portfolio Administrators IAM group"
  value       = aws_iam_group.portfolio_admin.name
}

output "cross_account_deployment_role_arn" {
  description = "ARN of the cross-account deployment role"
  value       = var.enable_cross_account ? aws_iam_role.cross_account_deployment[0].arn : null
}

output "cross_account_monitoring_role_arn" {
  description = "ARN of the cross-account monitoring role"
  value       = var.enable_cross_account ? aws_iam_role.cross_account_monitoring[0].arn : null
}

output " scp_policy_arn" {
  description = "ARN of the service control policy"
  value       = var.enable_organizations ? aws_organizations_policy.portfolio_scp[0].arn : null
}

output "organizational_unit_id" {
  description = "ID of the portfolio organizational unit"
  value       = var.enable_organizations ? aws_organizations_organizational_unit.portfolio_ou[0].id : null
}