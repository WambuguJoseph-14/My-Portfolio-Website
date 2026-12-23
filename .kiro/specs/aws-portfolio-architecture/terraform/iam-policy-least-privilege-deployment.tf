# Least-Privilege IAM Policy for GitHub Actions Deployment
# This policy follows the principle of least privilege for portfolio deployment

variable "account_id" {
  description = "AWS Account ID"
  type        = string
}

variable "amplify_app_id" {
  description = "Amplify App ID"
  type        = string
}

variable "branch_name" {
  description = "Deployment branch name (production/staging)"
  type        = string
  default     = "main"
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

variable "session_duration" {
  description = "Maximum session duration in seconds (1 hour to 12 hours)"
  type        = number
  default     = 3600
}

variable "artifact_bucket_name" {
  description = "S3 artifact bucket name"
  type        = string
}

variable "acm_certificate_id" {
  description = "ACM Certificate ID"
  type        = string
  default     = ""
}

locals {
  session_duration_seconds = var.session_duration
}

resource "aws_iam_policy" "deployment_policy" {
  name        = "amplify-${var.branch_name}-deployment-policy"
  description = "Least-privilege policy for Amplify deployment"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "AmplifyDeploymentSpecificApp"
        Effect = "Allow"
        Action = [
          "amplify:CreateDeployment",
          "amplify:GetApp",
          "amplify:GetBranch",
          "amplify:ListApps",
          "amplify:ListBranches",
          "amplify:StartDeployment",
          "amplify:StopDeployment"
        ]
        Resource = [
          "arn:aws:amplify:us-east-1:${var.account_id}:apps/${var.amplify_app_id}",
          "arn:aws:amplify:us-east-1:${var.account_id}:apps/${var.amplify_app_id}/branches/${var.branch_name}"
        ]
      },
      {
        Sid = "AmplifyReadSpecificApp"
        Effect = "Allow"
        Action = [
          "amplify:GetDeployment",
          "amplify:ListDeployments",
          "amplify:GetJob",
          "amplify:ListJobs"
        ]
        Resource = [
          "arn:aws:amplify:us-east-1:${var.account_id}:apps/${var.amplify_app_id}",
          "arn:aws:amplify:us-east-1:${var.account_id}:apps/${var.amplify_app_id}/branches/${var.branch_name}",
          "arn:aws:amplify:us-east-1:${var.account_id}:apps/${var.amplify_app_id}/deployments/*",
          "arn:aws:amplify:us-east-1:${var.account_id}:apps/${var.amplify_app_id}/jobs/*"
        ]
      },
      {
        Sid = "S3DeploymentBucketAccess"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:GetObject",
          "s3:GetObjectAcl",
          "s3:DeleteObject",
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ]
        Resource = [
          "arn:aws:s3:::${var.artifact_bucket_name}",
          "arn:aws:s3:::${var.artifact_bucket_name}/*"
        ]
      },
      {
        Sid = "CloudFrontInvalidationSpecificDistribution"
        Effect = "Allow"
        Action = [
          "cloudfront:CreateInvalidation",
          "cloudfront:GetInvalidation",
          "cloudfront:ListInvalidations"
        ]
        Resource = [
          "arn:aws:cloudfront::${var.account_id}:distribution/${var.cloudfront_distribution_id}"
        ]
      },
      {
        Sid = "ACMReadSpecificDomain"
        Effect = "Allow"
        Action = [
          "acm:DescribeCertificate",
          "acm:GetCertificate",
          "acm:ListCertificates"
        ]
        Resource = [
          "arn:aws:acm:us-east-1:${var.account_id}:certificate/${var.acm_certificate_id}"
        ]
      },
      {
        Sid = "Route53SpecificHostedZones"
        Effect = "Allow"
        Action = [
          "route53:GetChange",
          "route53:GetHostedZone",
          "route53:ListHostedZones",
          "route53:ListResourceRecordSets"
        ]
        Resource = [
          "arn:aws:route53:::hostedzone/${var.hosted_zone_id}",
          "arn:aws:route53:::hostedzone/${var.staging_hosted_zone_id}",
          "arn:aws:route53:::change/*"
        ]
      },
      {
        Sid = "CloudWatchLogsSpecificGroup"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:FilterLogEvents"
        ]
        Resource = [
          "arn:aws:logs:us-east-1:${var.account_id}:log-group:/aws/amplify/${var.amplify_app_id}/*",
          "arn:aws:logs:us-east-1:${var.account_id}:log-group:/aws/amplify/${var.amplify_app_id}:log-stream:*"
        ]
      },
      {
        Sid = "IAMPassRoleForAmplify"
        Effect = "Allow"
        Action = [
          "iam:PassRole"
        ]
        Resource = "arn:aws:iam::${var.account_id}:role/amplify-${var.branch_name}-role"
        Condition = {
          StringEquals = {
            "iam:PassedToService" = "amplify.amazonaws.com"
          }
        }
      },
      {
        Sid = "STSAssumeRoleForSession"
        Effect = "Allow"
        Action = [
          "sts:AssumeRole",
          "sts:AssumeRoleWithSAML",
          "sts:AssumeRoleWithWebIdentity"
        ]
        Resource = [
          "arn:aws:iam::${var.account_id}:role/amplify-${var.branch_name}-role",
          "arn:aws:iam::${var.account_id}:role/amplify-${var.branch_name}-read-only-role"
        ]
        Condition = {
          StringEquals = {
            "sts:RoleSessionName" = "github-actions-deploy-*"
          }
          NumericLessThan = {
            "sts:DurationSeconds" = local.session_duration_seconds
          }
        }
      }
    ]
  })

  tags = {
    Name        = "amplify-${var.branch_name}-deployment-policy"
    Environment = var.branch_name
    ManagedBy   = "Terraform"
  }
}