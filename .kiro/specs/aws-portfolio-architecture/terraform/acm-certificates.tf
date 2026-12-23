# ACM Certificate Configuration for Joseph Wambugu Portfolio
# This module implements ACM certificates for primary and staging domains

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

variable "allowed_domains" {
  description = "Additional domains to include in certificate"
  type        = list(string)
  default     = ["*.josephwambugu.com", "*.staging.josephwambugu.com"]
}

variable "enable_acm_certificate" {
  description = "Enable ACM certificate creation"
  type        = bool
  default     = true
}

# Primary ACM Certificate
resource "aws_acm_certificate" "primary" {
  count = var.enable_acm_certificate ? 1 : 0

  domain_name       = var.primary_domain
  validation_method = "DNS"

  subject_alternative_names = var.allowed_domains

  options {
    certificate_transparency_logging_preference = "ENABLED"
  }

  tags = {
    Name        = "${var.primary_domain}-certificate"
    Environment = "production"
    Type        = "primary"
  }
}

# Staging ACM Certificate
resource "aws_acm_certificate" "staging" {
  count = var.enable_acm_certificate ? 1 : 0

  domain_name       = var.staging_domain
  validation_method = "DNS"

  subject_alternative_names = ["*.${var.staging_domain}"]

  options {
    certificate_transparency_logging_preference = "ENABLED"
  }

  tags = {
    Name        = "${var.staging_domain}-certificate"
    Environment = "staging"
    Type        = "staging"
  }
}

# ACM Certificate Validation
resource "aws_acm_certificate_validation" "primary" {
  count = var.enable_acm_certificate ? 1 : 0

  certificate_arn         = aws_acm_certificate.primary[0].arn
  validation_record_fqdns = [for record in aws_route53_record.acm_validation_primary : record.fqdn]
}

resource "aws_acm_certificate_validation" "staging" {
  count = var.enable_acm_certificate ? 1 : 0

  certificate_arn         = aws_acm_certificate.staging[0].arn
  validation_record_fqdns = [for record in aws_route53_record.acm_validation_staging : record.fqdn]
}

# Output Certificate ARNs
output "primary_certificate_arn" {
  description = "Primary certificate ARN"
  value       = var.enable_acm_certificate ? aws_acm_certificate.primary[0].arn : null
}

output "staging_certificate_arn" {
  description = "Staging certificate ARN"
  value       = var.enable_acm_certificate ? aws_acm_certificate.staging[0].arn : null
}

output "primary_certificate_domain_validation_options" {
  description = "Primary certificate domain validation options"
  value       = var.enable_acm_certificate ? aws_acm_certificate.primary[0].domain_validation_options : null
}

output "staging_certificate_domain_validation_options" {
  description = "Staging certificate domain validation options"
  value       = var.enable_acm_certificate ? aws_acm_certificate.staging[0].domain_validation_options : null
}