# Custom Domain Mapping Configuration for Joseph Wambugu Portfolio
# This module implements ACM certificates, domain associations, and DNS validation for custom domains

variable "primary_domain" {
  description = "Primary domain name for production"
  type        = string
  default     = "josephwambugu.com"
}

variable "staging_domain" {
  description = "Domain name for staging environment"
  type        = string
  default     = "staging.josephwambugu.com"
}

variable "www_domain" {
  description = "WWW subdomain for production"
  type        = string
  default     = "www.josephwambugu.com"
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

variable "enable_acm_certificates" {
  description = "Enable ACM certificate creation"
  type        = bool
  default     = true
}

variable "enable_domain_association" {
  description = "Enable custom domain association with Amplify"
  type        = bool
  default     = true
}

variable "enable_ssl_redirect" {
  description = "Enable HTTP to HTTPS redirect"
  type        = bool
  default     = true
}

variable "enable_www_redirect" {
  description = "Enable www to non-www redirect"
  type        = bool
  default     = true
}

variable "certificate_wait_timeout" {
  description = "Timeout for certificate validation"
  type        = string
  default     = "30m"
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

# ACM Certificates

## Primary Domain Certificate
resource "aws_acm_certificate" "primary" {
  count = var.enable_acm_certificates ? 1 : 0

  domain_name               = var.primary_domain
  subject_alternative_names = [var.www_domain, "*.${var.primary_domain}"]
  validation_method         = "DNS"

  options {
    certificate_transparency_logging_preference = "ENABLED"
  }

  tags = {
    Name        = "${var.primary_domain}-certificate"
    Environment = var.environment
    Type        = "primary"
    ManagedBy   = "Terraform"
  }
}

## Staging Domain Certificate
resource "aws_acm_certificate" "staging" {
  count = var.enable_acm_certificates ? 1 : 0

  domain_name               = var.staging_domain
  subject_alternative_names = ["*.${var.staging_domain}"]
  validation_method         = "DNS"

  options {
    certificate_transparency_logging_preference = "ENABLED"
  }

  tags = {
    Name        = "${var.staging_domain}-certificate"
    Environment = var.environment
    Type        = "staging"
    ManagedBy   = "Terraform"
  }
}

## WWW Certificate (optional)
resource "aws_acm_certificate" "www" {
  count = var.enable_acm_certificates && var.enable_www_redirect ? 1 : 0

  domain_name               = var.www_domain
  subject_alternative_names = [var.primary_domain]
  validation_method         = "DNS"

  options {
    certificate_transparency_logging_preference = "ENABLED"
  }

  tags = {
    Name        = "${var.www_domain}-certificate"
    Environment = var.environment
    Type        = "www"
    ManagedBy   = "Terraform"
  }
}

# ACM Certificate Validation

## Primary Domain Validation
resource "aws_route53_record" "acm_validation_primary" {
  for_each = {
    for record in var.enable_acm_certificates ? aws_acm_certificate.primary[0].domain_validation_options : []
    : record.domain_name => {
      name   = record.resource_record_name
      type   = record.resource_record_type
      value  = record.resource_record_value
    }
  }

  count = var.enable_acm_certificates ? 1 : 0

  zone_id = var.hosted_zone_id != "" ? var.hosted_zone_id : aws_route53_zone.primary[0].id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.value]

  tags = {
    Name        = "${each.key}-acm-validation"
    Environment = var.environment
    Type        = "acm"
  }
}

resource "aws_acm_certificate_validation" "primary" {
  count = var.enable_acm_certificates ? 1 : 0

  certificate_arn         = aws_acm_certificate.primary[0].arn
  validation_record_fqdns = [for record in aws_route53_record.acm_validation_primary : record.fqdn]

  timeouts {
    create = var.certificate_wait_timeout
  }
}

## Staging Domain Validation
resource "aws_route53_record" "acm_validation_staging" {
  for_each = {
    for record in var.enable_acm_certificates ? aws_acm_certificate.staging[0].domain_validation_options : []
    : record.domain_name => {
      name   = record.resource_record_name
      type   = record.resource_record_type
      value  = record.resource_record_value
    }
  }

  count = var.enable_acm_certificates ? 1 : 0

  zone_id = var.staging_hosted_zone_id != "" ? var.staging_hosted_zone_id : aws_route53_zone.staging[0].id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.value]

  tags = {
    Name        = "${each.key}-acm-validation"
    Environment = var.environment
    Type        = "acm"
  }
}

resource "aws_acm_certificate_validation" "staging" {
  count = var.enable_acm_certificates ? 1 : 0

  certificate_arn         = aws_acm_certificate.staging[0].arn
  validation_record_fqdns = [for record in aws_route53_record.acm_validation_staging : record.fqdn]

  timeouts {
    create = var.certificate_wait_timeout
  }
}

## WWW Domain Validation
resource "aws_route53_record" "acm_validation_www" {
  for_each = {
    for record in var.enable_acm_certificates && var.enable_www_redirect ? aws_acm_certificate.www[0].domain_validation_options : []
    : record.domain_name => {
      name   = record.resource_record_name
      type   = record.resource_record_type
      value  = record.resource_record_value
    }
  }

  count = var.enable_acm_certificates && var.enable_www_redirect ? 1 : 0

  zone_id = var.hosted_zone_id != "" ? var.hosted_zone_id : aws_route53_zone.primary[0].id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.value]

  tags = {
    Name        = "${each.key}-acm-validation"
    Environment = var.environment
    Type        = "acm"
  }
}

resource "aws_acm_certificate_validation" "www" {
  count = var.enable_acm_certificates && var.enable_www_redirect ? 1 : 0

  certificate_arn         = aws_acm_certificate.www[0].arn
  validation_record_fqdns = [for record in aws_route53_record.acm_validation_www : record.fqdn]

  timeouts {
    create = var.certificate_wait_timeout
  }
}

# Domain Associations for Amplify

resource "aws_amplify_domain_association" "primary" {
  count = var.enable_domain_association ? 1 : 0

  app_id      = var.amplify_app_id != "" ? var.amplify_app_id : aws_amplify_app.primary[0].app_id
  domain_name = var.primary_domain
  enable_auto_sub_domain = true

  auto_sub_domain_creation_patterns = [
    "staging",
    "preview-*"
  ]

  auto_sub_domain_iam_role = aws_iam_role.amplify_domain_association[0].arn

  sub_domain_settings {
    branch_name = var.enable_domain_association ? aws_amplify_branch.primary[0].branch_name : ""
    prefix      = ""
  }

  sub_domain_settings {
    branch_name = var.enable_domain_association ? aws_amplify_branch.staging[0].branch_name : ""
    prefix      = "staging"
  }

  dynamic "sub_domain_settings" {
    for_each = var.enable_www_redirect ? [1] : []
    content {
      branch_name = var.enable_domain_association ? aws_amplify_branch.primary[0].branch_name : ""
      prefix      = "www"
    }
  }

  tags = {
    Name        = "${var.primary_domain}-domain-association"
    Environment = var.environment
    Type        = "primary"
  }
}

resource "aws_amplify_domain_association" "staging" {
  count = var.enable_domain_association ? 1 : 0

  app_id      = var.amplify_app_id != "" ? var.amplify_app_id : aws_amplify_app.staging[0].app_id
  domain_name = var.staging_domain
  enable_auto_sub_domain = true

  auto_sub_domain_creation_patterns = [
    "staging-*",
    "preview-*"
  ]

  auto_sub_domain_iam_role = aws_iam_role.amplify_domain_association[0].arn

  sub_domain_settings {
    branch_name = var.enable_domain_association ? aws_amplify_branch.staging[0].branch_name : ""
    prefix      = ""
  }

  tags = {
    Name        = "${var.staging_domain}-domain-association"
    Environment = var.environment
    Type        = "staging"
  }
}

# IAM Role for Domain Association

resource "aws_iam_role" "amplify_domain_association" {
  count = var.enable_domain_association ? 1 : 0

  name = "amplify-${var.environment}-domain-association-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "AllowAmplify"
        Effect = "Allow"
        Action = [
          "sts:AssumeRole"
        ]
        Principal = {
          Service = "amplify.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "amplify-${var.environment}-domain-association-role"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_iam_role_policy" "amplify_domain_association" {
  count = var.enable_domain_association ? 1 : 0

  name = "amplify-${var.environment}-domain-association-policy"
  role = aws_iam_role.amplify_domain_association[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid = "Route53HostedZoneRead"
        Effect = "Allow"
        Action = [
          "route53:GetHostedZone",
          "route53:ListHostedZones"
        ]
        Resource = "*"
      },
      {
        Sid = "Route53RecordSetChange"
        Effect = "Allow"
        Action = [
          "route53:ChangeResourceRecordSets"
        ]
        Resource = [
          var.hosted_zone_id != "" ? "arn:aws:route53:::hostedzone/${var.hosted_zone_id}" : aws_route53_zone.primary[0].arn
        ]
      },
      {
        Sid = "ACMRead"
        Effect = "Allow"
        Action = [
          "acm:DescribeCertificate",
          "acm:GetCertificate"
        ]
        Resource = [
          aws_acm_certificate.primary[0].arn,
          aws_acm_certificate.staging[0].arn,
          var.enable_www_redirect ? aws_acm_certificate.www[0].arn : ""
        ]
      },
      {
        Sid = "IAMPassRole"
        Effect = "Allow"
        Action = [
          "iam:PassRole"
        ]
        Resource = aws_iam_role.amplify_domain_association[0].arn
        Condition = {
          StringEquals = {
            "iam:PassedToService" = "amplify.amazonaws.com"
          }
        }
      }
    ]
  })
}

# Route 53 DNS Records for Custom Domains

## Primary Domain A Record
resource "aws_route53_record" "primary_a" {
  count = var.enable_acm_certificates ? 1 : 0

  zone_id = var.hosted_zone_id != "" ? var.hosted_zone_id : aws_route53_zone.primary[0].id
  name    = var.primary_domain
  type    = "A"

  alias {
    name                   = var.enable_domain_association ? aws_amplify_domain_association.primary[0].custom_sub_domain[0].associated_domain : aws_amplify_app.primary[0].default_domain
    zone_id                = var.enable_domain_association ? aws_amplify_domain_association.primary[0].custom_sub_domain[0].hosted_zone_id : aws_amplify_app.primary[0].default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.primary_domain}-a-record"
    Environment = var.environment
    Type        = "primary"
  }
}

## Primary Domain AAAA Record
resource "aws_route53_record" "primary_aaaa" {
  count = var.enable_acm_certificates ? 1 : 0

  zone_id = var.hosted_zone_id != "" ? var.hosted_zone_id : aws_route53_zone.primary[0].id
  name    = var.primary_domain
  type    = "AAAA"

  alias {
    name                   = var.enable_domain_association ? aws_amplify_domain_association.primary[0].custom_sub_domain[0].associated_domain : aws_amplify_app.primary[0].default_domain
    zone_id                = var.enable_domain_association ? aws_amplify_domain_association.primary[0].custom_sub_domain[0].hosted_zone_id : aws_amplify_app.primary[0].default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.primary_domain}-aaaa-record"
    Environment = var.environment
    Type        = "primary"
  }
}

## WWW Domain CNAME Record (redirects to primary)
resource "aws_route53_record" "www_cname" {
  count = var.enable_acm_certificates && var.enable_www_redirect ? 1 : 0

  zone_id = var.hosted_zone_id != "" ? var.hosted_zone_id : aws_route53_zone.primary[0].id
  name    = var.www_domain
  type    = "CNAME"
  ttl     = 300
  records = [var.primary_domain]

  tags = {
    Name        = "${var.www_domain}-cname"
    Environment = var.environment
    Type        = "redirect"
  }
}

## Staging Domain A Record
resource "aws_route53_record" "staging_a" {
  count = var.enable_acm_certificates ? 1 : 0

  zone_id = var.staging_hosted_zone_id != "" ? var.staging_hosted_zone_id : aws_route53_zone.staging[0].id
  name    = var.staging_domain
  type    = "A"

  alias {
    name                   = var.enable_domain_association ? aws_amplify_domain_association.staging[0].custom_sub_domain[0].associated_domain : aws_amplify_app.staging[0].default_domain
    zone_id                = var.enable_domain_association ? aws_amplify_domain_association.staging[0].custom_sub_domain[0].hosted_zone_id : aws_amplify_app.staging[0].default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.staging_domain}-a-record"
    Environment = var.environment
    Type        = "staging"
  }
}

## Staging Domain AAAA Record
resource "aws_route53_record" "staging_aaaa" {
  count = var.enable_acm_certificates ? 1 : 0

  zone_id = var.staging_hosted_zone_id != "" ? var.staging_hosted_zone_id : aws_route53_zone.staging[0].id
  name    = var.staging_domain
  type    = "AAAA"

  alias {
    name                   = var.enable_domain_association ? aws_amplify_domain_association.staging[0].custom_sub_domain[0].associated_domain : aws_amplify_app.staging[0].default_domain
    zone_id                = var.enable_domain_association ? aws_amplify_domain_association.staging[0].custom_sub_domain[0].hosted_zone_id : aws_amplify_app.staging[0].default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.staging_domain}-aaaa-record"
    Environment = var.environment
    Type        = "staging"
  }
}

# Certificate Options Output

output "primary_certificate_arn" {
  description = "Primary domain certificate ARN"
  value       = var.enable_acm_certificates ? aws_acm_certificate.primary[0].arn : null
}

output "staging_certificate_arn" {
  description = "Staging domain certificate ARN"
  value       = var.enable_acm_certificates ? aws_acm_certificate.staging[0].arn : null
}

output "www_certificate_arn" {
  description = "WWW domain certificate ARN"
  value       = var.enable_acm_certificates && var.enable_www_redirect ? aws_acm_certificate.www[0].arn : null
}

output "primary_certificate_domain_validation_options" {
  description = "Primary domain certificate validation options"
  value       = var.enable_acm_certificates ? aws_acm_certificate.primary[0].domain_validation_options : null
}

output "staging_certificate_domain_validation_options" {
  description = "Staging domain certificate validation options"
  value       = var.enable_acm_certificates ? aws_acm_certificate.staging[0].domain_validation_options : null
}

output "domain_association_primary" {
  description = "Primary domain association details"
  value       = var.enable_domain_association ? aws_amplify_domain_association.primary[0] : null
}

output "domain_association_staging" {
  description = "Staging domain association details"
  value       = var.enable_domain_association ? aws_amplify_domain_association.staging[0] : null
}

output "amplify_domain_association_role_arn" {
  description = "IAM role ARN for Amplify domain association"
  value       = var.enable_domain_association ? aws_iam_role.amplify_domain_association[0].arn : null
}

output "route53_records" {
  description = "Route 53 record details for custom domains"
  value = {
    primary_a  = var.enable_acm_certificates ? aws_route53_record.primary_a[0].fqdn : null
    primary_aaaa = var.enable_acm_certificates ? aws_route53_record.primary_aaaa[0].fqdn : null
    www_cname  = var.enable_acm_certificates && var.enable_www_redirect ? aws_route53_record.www_cname[0].fqdn : null
    staging_a  = var.enable_acm_certificates ? aws_route53_record.staging_a[0].fqdn : null
    staging_aaaa = var.enable_acm_certificates ? aws_route53_record.staging_aaaa[0].fqdn : null
  }
}