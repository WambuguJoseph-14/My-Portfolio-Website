# IAM Policy for Custom Domain Management
# This module implements least-privilege IAM policies for ACM, Route 53, and Amplify domain operations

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

variable "primary_domain" {
  description = "Primary domain name"
  type        = string
  default     = "josephwambugu.com"
}

variable "staging_domain" {
  description = "Staging domain name"
  type        = string
  default     = "staging.josephwambugu.com"
}

variable "hosted_zone_id" {
  description = "Route 53 hosted zone ID for primary domain"
  type        = string
  default     = ""
}

variable "staging_hosted_zone_id" {
  description = "Route 53 hosted zone ID for staging domain"
  type        = string
  default     = ""
}

# ACM Certificate Permissions Policy
resource "aws_iam_policy" "acm_certificates" {
  name = "amplify-${var.environment}-acm-certificates"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "ACMReadCertificates"
        Effect = "Allow"
        Action = [
          "acm:DescribeCertificate",
          "acm:GetCertificate",
          "acm:ListCertificates"
        ]
        Resource = "*"
      },
      {
        Sid = "ACMRequestCertificates"
        Effect = "Allow"
        Action = [
          "acm:RequestCertificate",
          "acm:AddTagsToCertificate"
        ]
        Resource = "*"
      },
      {
        Sid = "ACMDeleteCertificates"
        Effect = "Allow"
        Action = [
          "acm:DeleteCertificate"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:ResourceTag/Environment" = var.environment
          }
        }
      },
      {
        Sid = "ACMExportCertificates"
        Effect = "Allow"
        Action = [
          "acm:ExportCertificate"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:ResourceTag/Environment" = var.environment
          }
        }
      }
    ]
  })

  tags = {
    Name        = "amplify-${var.environment}-acm-certificates"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Route 53 DNS Validation Policy
resource "aws_iam_policy" "route53_dns_validation" {
  name = "amplify-${var.environment}-route53-dns-validation"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "Route53GetHostedZone"
        Effect = "Allow"
        Action = [
          "route53:GetHostedZone"
        ]
        Resource = [
          var.hosted_zone_id != "" ? "arn:aws:route53:::hostedzone/${var.hosted_zone_id}" : "arn:aws:route53:::hostedzone/${aws_route53_zone.primary[0].id}"
        ]
      },
      {
        Sid = "Route53ListHostedZones"
        Effect = "Allow"
        Action = [
          "route53:ListHostedZones"
        ]
        Resource = "*"
      },
      {
        Sid = "Route53ChangeResourceRecordSets"
        Effect = "Allow"
        Action = [
          "route53:ChangeResourceRecordSets"
        ]
        Resource = [
          var.hosted_zone_id != "" ? "arn:aws:route53:::hostedzone/${var.hosted_zone_id}" : "arn:aws:route53:::hostedzone/${aws_route53_zone.primary[0].id}",
          var.staging_hosted_zone_id != "" ? "arn:aws:route53:::hostedzone/${var.staging_hosted_zone_id}" : "arn:aws:route53:::hostedzone/${aws_route53_zone.staging[0].id}"
        ]
      },
      {
        Sid = "Route53GetChange"
        Effect = "Allow"
        Action = [
          "route53:GetChange"
        ]
        Resource = "arn:aws:route53:::change/*"
      },
      {
        Sid = "Route53ListResourceRecordSets"
        Effect = "Allow"
        Action = [
          "route53:ListResourceRecordSets"
        ]
        Resource = [
          var.hosted_zone_id != "" ? "arn:aws:route53:::hostedzone/${var.hosted_zone_id}" : "arn:aws:route53:::hostedzone/${aws_route53_zone.primary[0].id}",
          var.staging_hosted_zone_id != "" ? "arn:aws:route53:::hostedzone/${var.staging_hosted_zone_id}" : "arn:aws:route53:::hostedzone/${aws_route53_zone.staging[0].id}"
        ]
      }
    ]
  })

  tags = {
    Name        = "amplify-${var.environment}-route53-dns-validation"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Amplify Domain Association Policy
resource "aws_iam_policy" "amplify_domain_association" {
  name = "amplify-${var.environment}-amplify-domain-association"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "AmplifyGetApp"
        Effect = "Allow"
        Action = [
          "amplify:GetApp",
          "amplify:ListApps"
        ]
        Resource = "arn:aws:amplify:${var.region}:${var.account_id}:apps/*"
      },
      {
        Sid = "AmplifyDomainAssociation"
        Effect = "Allow"
        Action = [
          "amplify:CreateDomainAssociation",
          "amplify:GetDomainAssociation",
          "amplify:ListDomainAssociations",
          "amplify:DeleteDomainAssociation"
        ]
        Resource = "arn:aws:amplify:${var.region}:${var.account_id}:apps/*"
      },
      {
        Sid = "AmplifyBranchOperations"
        Effect = "Allow"
        Action = [
          "amplify:GetBranch",
          "amplify:ListBranches"
        ]
        Resource = "arn:aws:amplify:${var.region}:${var.account_id}:apps/*"
      },
      {
        Sid = "IAMPassRole"
        Effect = "Allow"
        Action = [
          "iam:PassRole"
        ]
        Resource = "arn:aws:iam::${var.account_id}:role/amplify-${var.environment}-domain-association-role"
        Condition = {
          StringEquals = {
            "iam:PassedToService" = "amplify.amazonaws.com"
          }
        }
      }
    ]
  })

  tags = {
    Name        = "amplify-${var.environment}-amplify-domain-association"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# SSL/TLS Redirect Policy
resource "aws_iam_policy" "ssl_redirect" {
  name = "amplify-${var.environment}-ssl-redirect"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "CloudFrontGetDistribution"
        Effect = "Allow"
        Action = [
          "cloudfront:GetDistribution",
          "cloudfront:ListDistributions"
        ]
        Resource = "*"
      },
      {
        Sid = "CloudFrontCreateInvalidation"
        Effect = "Allow"
        Action = [
          "cloudfront:CreateInvalidation"
        ]
        Resource = "arn:aws:cloudfront::${var.account_id}:distribution/*"
      },
      {
        Sid = "S3ListBucket"
        Effect = "Allow"
        Action = [
          "s3:ListBucket"
        ]
        Resource = "arn:aws:s3:::*"
      },
      {
        Sid = "S3GetObject"
        Effect = "Allow"
        Action = [
          "s3:GetObject"
        ]
        Resource = "arn:aws:s3:::*/*"
      }
    ]
  })

  tags = {
    Name        = "amplify-${var.environment}-ssl-redirect"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Combined Domain Management Role
resource "aws_iam_role" "domain_management" {
  name = "amplify-${var.environment}-domain-management-role"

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
    Name        = "amplify-${var.environment}-domain-management-role"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Attach Policies to Domain Management Role
resource "aws_iam_role_policy_attachment" "acm_certificates" {
  role       = aws_iam_role.domain_management.name
  policy_arn = aws_iam_policy.acm_certificates.arn
}

resource "aws_iam_role_policy_attachment" "route53_dns_validation" {
  role       = aws_iam_role.domain_management.name
  policy_arn = aws_iam_policy.route53_dns_validation.arn
}

resource "aws_iam_role_policy_attachment" "amplify_domain_association" {
  role       = aws_iam_role.domain_management.name
  policy_arn = aws_iam_policy.amplify_domain_association.arn
}

resource "aws_iam_role_policy_attachment" "ssl_redirect" {
  role       = aws_iam_role.domain_management.name
  policy_arn = aws_iam_policy.ssl_redirect.arn
}

# GitHub Actions OIDC Principal for Domain Management
resource "aws_iam_role" "github_domain_management" {
  name = "amplify-${var.environment}-github-domain-management"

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
    Name        = "amplify-${var.environment}-github-domain-management"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

# Attach Policies to GitHub Domain Management Role
resource "aws_iam_role_policy_attachment" "github_acm_certificates" {
  role       = aws_iam_role.github_domain_management.name
  policy_arn = aws_iam_policy.acm_certificates.arn
}

resource "aws_iam_role_policy_attachment" "github_route53_dns_validation" {
  role       = aws_iam_role.github_domain_management.name
  policy_arn = aws_iam_policy.route53_dns_validation.arn
}

resource "aws_iam_role_policy_attachment" "github_amplify_domain_association" {
  role       = aws_iam_role.github_domain_management.name
  policy_arn = aws_iam_policy.amplify_domain_association.arn
}

# Outputs
output "domain_management_role_arn" {
  description = "IAM role ARN for domain management"
  value       = aws_iam_role.domain_management.arn
}

output "github_domain_management_role_arn" {
  description = "IAM role ARN for GitHub domain management"
  value       = aws_iam_role.github_domain_management.arn
}

output "acm_certificates_policy_arn" {
  description = "ACM certificates policy ARN"
  value       = aws_iam_policy.acm_certificates.arn
}

output "route53_dns_validation_policy_arn" {
  description = "Route 53 DNS validation policy ARN"
  value       = aws_iam_policy.route53_dns_validation.arn
}

output "amplify_domain_association_policy_arn" {
  description = "Amplify domain association policy ARN"
  value       = aws_iam_policy.amplify_domain_association.arn
}

output "ssl_redirect_policy_arn" {
  description = "SSL redirect policy ARN"
  value       = aws_iam_policy.ssl_redirect.arn
}

output "iam_policies" {
  description = "IAM policies for domain management"
  value = {
    acm_certificates             = aws_iam_policy.acm_certificates.arn
    route53_dns_validation       = aws_iam_policy.route53_dns_validation.arn
    amplify_domain_association   = aws_iam_policy.amplify_domain_association.arn
    ssl_redirect                 = aws_iam_policy.ssl_redirect.arn
    domain_management_role       = aws_iam_role.domain_management.arn
    github_domain_management_role = aws_iam_role.github_domain_management.arn
  }
}