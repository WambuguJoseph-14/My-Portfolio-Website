# Route 53 Hosted Zone Configuration for Joseph Wambugu Portfolio
# This module implements Route 53 hosted zones for primary and staging domains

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

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "production"
}

variable "cloudfront_distribution_id" {
  description = "CloudFront distribution ID for primary domain"
  type        = string
  default     = ""
}

variable "staging_cloudfront_distribution_id" {
  description = "CloudFront distribution ID for staging domain"
  type        = string
  default     = ""
}

variable "enable_health_checks" {
  description = "Enable health checks for Route 53"
  type        = bool
  default     = true
}

variable "health_check_regions" {
  description = "Regions for health checks"
  type        = list(string)
  default     = ["us-east-1", "us-west-2", "eu-west-1"]
}

# Primary Hosted Zone
resource "aws_route53_zone" "primary" {
  name = var.primary_domain

  tags = {
    Name        = "${var.primary_domain}-primary"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Type        = "production"
  }
}

# Secondary Hosted Zone (Staging)
resource "aws_route53_zone" "staging" {
  name = var.staging_domain

  tags = {
    Name        = "${var.staging_domain}-staging"
    Environment = var.environment
    ManagedBy   = "Terraform"
    Type        = "staging"
  }
}

# Delegation Set for Child Zones
resource "aws_route53_delegation_set" "child_zones" {
  name = "${var.primary_domain}-delegation-set"
}

# Primary Hosted Zone NS Records
resource "aws_route53_record" "primary_ns" {
  zone_id = aws_route53_zone.primary.id
  name    = ""
  type    = "NS"
  ttl     = 300
  records = [
    aws_route53_zone.primary.name_servers[0],
    aws_route53_zone.primary.name_servers[1],
    aws_route53_zone.primary.name_servers[2],
    aws_route53_zone.primary.name_servers[3]
  ]
}

# Primary Hosted Zone SOA Records
resource "aws_route53_record" "primary_soa" {
  zone_id = aws_route53_zone.primary.id
  name    = ""
  type    = "SOA"
  ttl     = 900

  records = [
    join(" ", [
      aws_route53_zone.primary.name_servers[0],
      "hostmaster.${var.primary_domain}",
      1,
      7200,
      900,
      86400,
      300
    ])
  ]
}

# Primary Domain A Record (IPv4) - Alias to CloudFront
resource "aws_route53_record" "primary_a" {
  count = var.cloudfront_distribution_id != "" ? 1 : 0

  zone_id = aws_route53_zone.primary.id
  name    = var.primary_domain
  type    = "A"

  alias {
    name                   = var.cloudfront_distribution_id != "" ? data.aws_cloudfront_distribution.primary[0].domain_name : ""
    zone_id                = var.cloudfront_distribution_id != "" ? data.aws_cloudfront_distribution.primary[0].hosted_zone_id : ""
    evaluate_target_health = false
  }
}

# Primary Domain AAAA Record (IPv6) - Alias to CloudFront
resource "aws_route53_record" "primary_aaaa" {
  count = var.cloudfront_distribution_id != "" ? 1 : 0

  zone_id = aws_route53_zone.primary.id
  name    = var.primary_domain
  type    = "AAAA"

  alias {
    name                   = var.cloudfront_distribution_id != "" ? data.aws_cloudfront_distribution.primary[0].domain_name : ""
    zone_id                = var.cloudfront_distribution_id != "" ? data.aws_cloudfront_distribution.primary[0].hosted_zone_id : ""
    evaluate_target_health = false
  }
}

# Staging Domain A Record (IPv4) - Alias to Staging CloudFront
resource "aws_route53_record" "staging_a" {
  count = var.staging_cloudfront_distribution_id != "" ? 1 : 0

  zone_id = aws_route53_zone.staging.id
  name    = var.staging_domain
  type    = "A"

  alias {
    name                   = var.staging_cloudfront_distribution_id != "" ? data.aws_cloudfront_distribution.staging[0].domain_name : ""
    zone_id                = var.staging_cloudfront_distribution_id != "" ? data.aws_cloudfront_distribution.staging[0].hosted_zone_id : ""
    evaluate_target_health = false
  }
}

# ACM Certificate Validation Records - Primary
resource "aws_route53_record" "acm_validation_primary" {
  for_each = {
    for dns_record in aws_acm_certificate.primary.domain_validation_options :
    dns_record.domain_name => {
      name   = dns_record.resource_record_name
      record = dns_record.resource_record_value
      type   = dns_record.resource_record_type
    }
    if can(dns_record.resource_record_name)
  }

  zone_id = aws_route53_zone.primary.id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]
}

# ACM Certificate Validation Records - Staging
resource "aws_route53_record" "acm_validation_staging" {
  for_each = {
    for dns_record in aws_acm_certificate.staging.domain_validation_options :
    dns_record.domain_name => {
      name   = dns_record.resource_record_name
      record = dns_record.resource_record_value
      type   = dns_record.resource_record_type
    }
    if can(dns_record.resource_record_name)
  }

  zone_id = aws_route53_zone.staging.id
  name    = each.value.name
  type    = each.value.type
  ttl     = 60
  records = [each.value.record]
}

# Health Checks for Primary Domain
resource "aws_route53_health_check" "primary_https" {
  count = var.enable_health_checks ? 1 : 0

  fqdn              = var.primary_domain
  port              = 443
  type              = "HTTPS"
  resource_path     = "/"
  failure_threshold = "3"
  request_interval  = 30

  tags = {
    Name        = "${var.primary_domain}-https-healthcheck"
    Environment = var.environment
  }
}

resource "aws_route53_health_check" "primary_http" {
  count = var.enable_health_checks ? 1 : 0

  fqdn              = var.primary_domain
  port              = 80
  type              = "HTTP"
  resource_path     = "/"
  failure_threshold = "3"
  request_interval  = 30

  tags = {
    Name        = "${var.primary_domain}-http-healthcheck"
    Environment = var.environment
  }
}

# Health Check Observers (Multi-region monitoring)
resource "aws_route53_health_check" "primary_observers" {
  for_each = toset(var.health_check_regions)

  region            = each.value
  fqdn              = var.primary_domain
  port              = 443
  type              = "HTTPS"
  resource_path     = "/"
  failure_threshold = "3"
  request_interval  = 30
  measure_latency   = true

  tags = {
    Name        = "${var.primary_domain}-https-healthcheck-${each.value}"
    Region      = each.value
    Environment = var.environment
  }
}

# DNS Failover Configuration
resource "aws_route53_health_check" "failover_primary" {
  count = var.enable_health_checks ? 1 : 0

  type              = "CALCULATED"
  child_health_threshold = 1
  child_healthchecks  = [
    aws_route53_health_check.primary_https[0].id,
    aws_route53_health_check.primary_http[0].id
  ]

  tags = {
    Name        = "${var.primary_domain}-failover-healthcheck"
    Environment = var.environment
  }
}

# Data sources for CloudFront distributions
data "aws_cloudfront_distribution" "primary" {
  count = var.cloudfront_distribution_id != "" ? 1 : 0
  id    = var.cloudfront_distribution_id
}

data "aws_cloudfront_distribution" "staging" {
  count = var.staging_cloudfront_distribution_id != "" ? 1 : 0
  id    = var.staging_cloudfront_distribution_id
}

# Outputs
output "primary_hosted_zone_id" {
  description = "Primary hosted zone ID"
  value       = aws_route53_zone.primary.id
}

output "primary_hosted_zone_name_servers" {
  description = "Primary hosted zone name servers"
  value       = aws_route53_zone.primary.name_servers
}

output "staging_hosted_zone_id" {
  description = "Staging hosted zone ID"
  value       = aws_route53_zone.staging.id
}

output "staging_hosted_zone_name_servers" {
  description = "Staging hosted zone name servers"
  value       = aws_route53_zone.staging.name_servers
}

output "delegation_set_id" {
  description = "Delegation set ID for child zones"
  value       = aws_route53_delegation_set.child_zones.id
}

output "health_check_ids" {
  description = "Health check IDs"
  value = {
    primary_https      = var.enable_health_checks && length(aws_route53_health_check.primary_https) > 0 ? aws_route53_health_check.primary_https[0].id : null
    primary_http       = var.enable_health_checks && length(aws_route53_health_check.primary_http) > 0 ? aws_route53_health_check.primary_http[0].id : null
    primary_failover   = var.enable_health_checks && length(aws_route53_health_check.failover_primary) > 0 ? aws_route53_health_check.failover_primary[0].id : null
    primary_observers  = {
      for k, v in aws_route53_health_check.primary_observers : k => v.id
    }
  }
}