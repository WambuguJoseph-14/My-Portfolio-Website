# Least-Privilege IAM Policy for Monitoring
# Read-only access to monitoring resources without write permissions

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

variable "log_bucket_name" {
  description = "S3 log bucket name"
  type        = string
  default     = ""
}

variable "acm_certificate_id" {
  description = "ACM Certificate ID"
  type        = string
  default     = ""
}

resource "aws_iam_policy" "monitoring_policy" {
  name        = "amplify-monitoring-read-only-policy"
  description = "Read-only policy for monitoring and debugging"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "AmplifyReadOnlyAccess"
        Effect = "Allow"
        Action = [
          "amplify:GetApp",
          "amplify:GetBranch",
          "amplify:ListApps",
          "amplify:ListBranches",
          "amplify:GetDeployment",
          "amplify:ListDeployments",
          "amplify:GetJob",
          "amplify:ListJobs"
        ]
        Resource = [
          "arn:aws:amplify:us-east-1:${var.account_id}:apps/${var.amplify_app_id}",
          "arn:aws:amplify:us-east-1:${var.account_id}:apps/${var.amplify_app_id}/branches/*",
          "arn:aws:amplify:us-east-1:${var.account_id}:apps/${var.amplify_app_id}/deployments/*",
          "arn:aws:amplify:us-east-1:${var.account_id}:apps/${var.amplify_app_id}/jobs/*"
        ]
      },
      {
        Sid = "CloudFrontReadOnlyAccess"
        Effect = "Allow"
        Action = [
          "cloudfront:GetDistribution",
          "cloudfront:GetDistributionConfig",
          "cloudfront:ListDistributions",
          "cloudfront:GetInvalidation",
          "cloudfront:ListInvalidations",
          "cloudfront:GetOriginAccessIdentity",
          "cloudfront:ListOriginAccessIdentities"
        ]
        Resource = [
          "arn:aws:cloudfront::${var.account_id}:distribution/${var.cloudfront_distribution_id}",
          "arn:aws:cloudfront::${var.account_id}:origin-access-identity/*"
        ]
      },
      {
        Sid = "CloudWatchLogsReadOnlyAccess"
        Effect = "Allow"
        Action = [
          "logs:DescribeLogGroups",
          "logs:GetLogGroupFields",
          "logs:StartQuery",
          "logs:StopQuery",
          "logs:GetQueryResults",
          "logs:GetLogEvents",
          "logs:FilterLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = [
          "arn:aws:logs:us-east-1:${var.account_id}:log-group:/aws/amplify/${var.amplify_app_id}/*",
          "arn:aws:logs:us-east-1:${var.account_id}:log-group:/aws/amplify/${var.amplify_app_id}:log-stream:*",
          "arn:aws:logs:us-east-1:${var.account_id}:log-group:/aws/cloudfront/${var.cloudfront_distribution_id}/*"
        ]
      },
      {
        Sid = "CloudWatchMetricsReadOnlyAccess"
        Effect = "Allow"
        Action = [
          "cloudwatch:DescribeAlarms",
          "cloudwatch:ListMetrics",
          "cloudwatch:GetMetricData",
          "cloudwatch:GetInsightRuleReport"
        ]
        Resource = [
          "arn:aws:cloudwatch:us-east-1:${var.account_id}:alarm:*",
          "arn:aws:cloudwatch:us-east-1:${var.account_id}:metric:*"
        ]
      },
      {
        Sid = "ACMCertificateReadOnlyAccess"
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
        Sid = "Route53ReadOnlyAccess"
        Effect = "Allow"
        Action = [
          "route53:GetHostedZone",
          "route53:ListHostedZones",
          "route53:ListResourceRecordSets",
          "route53:GetHealthCheck",
          "route53:ListHealthChecks"
        ]
        Resource = [
          "arn:aws:route53:::hostedzone/${var.hosted_zone_id}",
          "arn:aws:route53:::hostedzone/${var.staging_hosted_zone_id}"
        ]
      },
      {
        Sid = "S3ReadArtifacts"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:GetObjectAcl",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::${var.artifact_bucket_name}",
          "arn:aws:s3:::${var.artifact_bucket_name}/*"
        ]
      },
      {
        Sid = "IAMReadOnlyAccess"
        Effect = "Allow"
        Action = [
          "iam:ListRoles",
          "iam:ListPolicies",
          "iam:GetRole",
          "iam:GetPolicy",
          "iam:ListAttachedRolePolicies"
        ]
        Resource = [
          "arn:aws:iam::${var.account_id}:role/amplify-*",
          "arn:aws:iam::${var.account_id}:policy/amplify-*"
        ]
      },
      {
        Sid = "S3ArtifactLogAccess"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:GetBucketLocation"
        ]
        Resource = [
          "arn:aws:s3:::${var.log_bucket_name}/*",
          "arn:aws:s3:::${var.log_bucket_name}"
        ]
      },
      {
        Sid = "CloudTrailReadOnlyAccess"
        Effect = "Allow"
        Action = [
          "cloudtrail:DescribeTrails",
          "cloudtrail:GetTrailStatus",
          "cloudtrail:LookupEvents"
        ]
        Resource = [
          "arn:aws:cloudtrail:us-east-1:${var.account_id}:trail/*"
        ]
      }
    ]
  })

  tags = {
    Name        = "amplify-monitoring-read-only-policy"
    Environment = "monitoring"
    ManagedBy   = "Terraform"
  }
}