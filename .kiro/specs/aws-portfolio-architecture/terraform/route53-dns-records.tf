# Route 53 DNS Records for Amplify Distribution
# This module implements DNS records for Amplify distribution integration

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

variable "enable_backend" {
  description = "Enable backend services"
  type        = bool
  default     = false
}

variable "enable_weighted_routing" {
  description = "Enable weighted routing policy"
  type        = bool
  default     = false
}

variable "enable_latency_routing" {
  description = "Enable latency-based routing policy"
  type        = bool
  default     = false
}

variable "enable_geolocation_routing" {
  description = "Enable geolocation routing policy"
  type        = bool
  default     = false
}

variable "enable_failover" {
  description = "Enable DNS failover"
  type        = bool
  default     = false
}

variable "enable_query_logging" {
  description = "Enable Route 53 query logging"
  type        = bool
  default     = true
}

variable "google_workspace_dkim_tokens" {
  description = "Google Workspace DKIM tokens for SPF records"
  type        = map(string)
  default     = {}
}

variable "enable_domain_verification" {
  description = "Enable domain verification TXT record"
  type        = bool
  default     = false
}

variable "google_site_verification_token" {
  description = "Google site verification token"
  type        = string
  default     = ""
}

# Primary Domain A Record (IPv4) - Alias to Amplify
resource "aws_route53_record" "primary_a" {
  zone_id = aws_route53_zone.primary.id
  name    = var.primary_domain
  type    = "A"

  alias {
    name                   = aws_amplify_app.primary.default_domain
    zone_id                = aws_amplify_app.primary.default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.primary_domain}-a-record"
    Environment = var.environment
    Type        = "primary"
  }
}

# Primary Domain AAAA Record (IPv6) - Alias to Amplify
resource "aws_route53_record" "primary_aaaa" {
  zone_id = aws_route53_zone.primary.id
  name    = var.primary_domain
  type    = "AAAA"

  alias {
    name                   = aws_amplify_app.primary.default_domain
    zone_id                = aws_amplify_app.primary.default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.primary_domain}-aaaa-record"
    Environment = var.environment
    Type        = "primary"
  }
}

# www Subdomain CNAME Record
resource "aws_route53_record" "www_cname" {
  zone_id = aws_route53_zone.primary.id
  name    = "www.${var.primary_domain}"
  type    = "CNAME"
  ttl     = 300
  records = [aws_amplify_app.primary.default_domain]

  tags = {
    Name        = "www.${var.primary_domain}-cname"
    Environment = var.environment
    Type        = "subdomain"
  }
}

# blog Subdomain CNAME Record
resource "aws_route53_record" "blog_cname" {
  zone_id = aws_route53_zone.primary.id
  name    = "blog.${var.primary_domain}"
  type    = "CNAME"
  ttl     = 300
  records = [aws_amplify_app.primary.default_domain]

  tags = {
    Name        = "blog.${var.primary_domain}-cname"
    Environment = var.environment
    Type        = "subdomain"
  }
}

# api Subdomain CNAME Record (for future backend)
resource "aws_route53_record" "api_cname" {
  count = var.enable_backend ? 1 : 0

  zone_id = aws_route53_zone.primary.id
  name    = "api.${var.primary_domain}"
  type    = "CNAME"
  ttl     = 300
  records = [aws_lb.api.dns_name]

  tags = {
    Name        = "api.${var.primary_domain}-cname"
    Environment = var.environment
    Type        = "backend"
  }
}

# SPF Record
resource "aws_route53_record" "primary_txt_spf" {
  zone_id = aws_route53_zone.primary.id
  name    = var.primary_domain
  type    = "TXT"
  ttl     = 300
  records = ["v=spf1 include:_spf.google.com ~all"]

  tags = {
    Name        = "${var.primary_domain}-spf-record"
    Environment = var.environment
    Type        = "email"
  }
}

# DKIM Records (if using Google Workspace)
resource "aws_route53_record" "primary_txt_dkim" {
  for_each = var.google_workspace_dkim_tokens

  zone_id = aws_route53_zone.primary.id
  name    = "${each.value}._domainkey"
  type    = "TXT"
  ttl     = 300
  records = ["v=DKIM1; k=rsa; p=${each.value}"]

  tags = {
    Name        = "${each.value}._domainkey.${var.primary_domain}-dkim"
    Environment = var.environment
    Type        = "email"
  }
}

# Domain Verification TXT Record
resource "aws_route53_record" "primary_txt_verification" {
  count = var.enable_domain_verification ? 1 : 0

  zone_id = aws_route53_zone.primary.id
  name    = var.primary_domain
  type    = "TXT"
  ttl     = 300
  records = ["google-site-verification=${var.google_site_verification_token}"]

  tags = {
    Name        = "${var.primary_domain}-verification-record"
    Environment = var.environment
    Type        = "verification"
  }
}

# Staging Domain A Record (IPv4) - Alias to Staging Amplify
resource "aws_route53_record" "staging_a" {
  zone_id = aws_route53_zone.staging.id
  name    = var.staging_domain
  type    = "A"

  alias {
    name                   = aws_amplify_app.staging.default_domain
    zone_id                = aws_amplify_app.staging.default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.staging_domain}-a-record"
    Environment = var.environment
    Type        = "staging"
  }
}

# Staging Domain AAAA Record (IPv6) - Alias to Staging Amplify
resource "aws_route53_record" "staging_aaaa" {
  zone_id = aws_route53_zone.staging.id
  name    = var.staging_domain
  type    = "AAAA"

  alias {
    name                   = aws_amplify_app.staging.default_domain
    zone_id                = aws_amplify_app.staging.default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.staging_domain}-aaaa-record"
    Environment = var.environment
    Type        = "staging"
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

  tags = {
    Name        = "${each.key}-acm-validation"
    Environment = var.environment
    Type        = "acm"
  }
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

  tags = {
    Name        = "${each.key}-acm-validation"
    Environment = var.environment
    Type        = "acm"
  }
}

# Simple Routing Policy (Default)
resource "aws_route53_record" "simple_primary" {
  zone_id = aws_route53_zone.primary.id
  name    = var.primary_domain
  type    = "A"

  alias {
    name                   = aws_amplify_app.primary.default_domain
    zone_id                = aws_amplify_app.primary.default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.primary_domain}-simple-routing"
    Environment = var.environment
    Routing     = "simple"
  }
}

# Weighted Routing Policy (if enabled)
resource "aws_route53_record" "weighted_primary_east" {
  count = var.enable_weighted_routing ? 1 : 0

  zone_id = aws_route53_zone.primary.id
  name    = var.primary_domain
  type    = "A"
  set_identifier = "us-east-1-weight"

  weighted_routing_policy {
    weight = 70
  }

  alias {
    name                   = aws_amplify_app.primary.default_domain
    zone_id                = aws_amplify_app.primary.default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.primary_domain}-weighted-us-east-1"
    Environment = var.environment
    Routing     = "weighted"
  }
}

resource "aws_route53_record" "weighted_primary_west" {
  count = var.enable_weighted_routing ? 1 : 0

  zone_id = aws_route53_zone.primary.id
  name    = var.primary_domain
  type    = "A"
  set_identifier = "us-west-2-weight"

  weighted_routing_policy {
    weight = 30
  }

  alias {
    name                   = aws_amplify_app.secondary.default_domain
    zone_id                = aws_amplify_app.secondary.default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.primary_domain}-weighted-us-west-2"
    Environment = var.environment
    Routing     = "weighted"
  }
}

# Latency-Based Routing Policy (if enabled)
resource "aws_route53_record" "latency_primary_east" {
  count = var.enable_latency_routing ? 1 : 0

  zone_id = aws_route53_zone.primary.id
  name    = var.primary_domain
  type    = "A"
  set_identifier = "us-east-1-latency"

  latency_routing_policy {
    region = "us-east-1"
  }

  alias {
    name                   = aws_amplify_app.primary.default_domain
    zone_id                = aws_amplify_app.primary.default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.primary_domain}-latency-us-east-1"
    Environment = var.environment
    Routing     = "latency"
  }
}

resource "aws_route53_record" "latency_primary_eu" {
  count = var.enable_latency_routing ? 1 : 0

  zone_id = aws_route53_zone.primary.id
  name    = var.primary_domain
  type    = "A"
  set_identifier = "eu-west-1-latency"

  latency_routing_policy {
    region = "eu-west-1"
  }

  alias {
    name                   = aws_amplify_app.primary.default_domain
    zone_id                = aws_amplify_app.primary.default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.primary_domain}-latency-eu-west-1"
    Environment = var.environment
    Routing     = "latency"
  }
}

# Geolocation Routing Policy (if enabled)
resource "aws_route53_record" "geolocation_africa" {
  count = var.enable_geolocation_routing ? 1 : 0

  zone_id = aws_route53_zone.primary.id
  name    = var.primary_domain
  type    = "A"
  set_identifier = "africa-geolocation"

  geolocation_routing_policy {
    continent = "AF"
  }

  alias {
    name                   = aws_amplify_app.primary.default_domain
    zone_id                = aws_amplify_app.primary.default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.primary_domain}-geolocation-africa"
    Environment = var.environment
    Routing     = "geolocation"
  }
}

resource "aws_route53_record" "geolocation_north_america" {
  count = var.enable_geolocation_routing ? 1 : 0

  zone_id = aws_route53_zone.primary.id
  name    = var.primary_domain
  type    = "A"
  set_identifier = "north-america-geolocation"

  geolocation_routing_policy {
    country = "US"
  }

  alias {
    name                   = aws_amplify_app.primary.default_domain
    zone_id                = aws_amplify_app.primary.default_sub_domain[0].hosted_zone_id
    evaluate_target_health = false
  }

  tags = {
    Name        = "${var.primary_domain}-geolocation-us"
    Environment = var.environment
    Routing     = "geolocation"
  }
}

# HTTPS Health Check
resource "aws_route53_health_check" "primary_https" {
  fqdn              = var.primary_domain
  port              = 443
  type              = "HTTPS"
  resource_path     = "/"
  failure_threshold = "3"
  request_interval  = 30
  enable_sni        = true

  tags = {
    Name        = "${var.primary_domain}-https-healthcheck"
    Environment = var.environment
  }
}

# HTTP Redirect Health Check
resource "aws_route53_health_check" "primary_http_redirect" {
  fqdn              = var.primary_domain
  port              = 80
  type              = "HTTP"
  resource_path     = "/"
  failure_threshold = "3"
  request_interval  = 30

  tags = {
    Name        = "${var.primary_domain}-http-redirect-healthcheck"
    Environment = var.environment
  }
}

# Multi-Region Health Check Observers
resource "aws_route53_health_check" "observer_us_east_1" {
  region            = "us-east-1"
  fqdn              = var.primary_domain
  port              = 443
  type              = "HTTPS"
  resource_path     = "/"
  failure_threshold = "3"
  request_interval  = 30
  measure_latency   = true

  tags = {
    Name        = "${var.primary_domain}-https-healthcheck-us-east-1"
    Region      = "us-east-1"
    Environment = var.environment
  }
}

resource "aws_route53_health_check" "observer_us_west_2" {
  region            = "us-west-2"
  fqdn              = var.primary_domain
  port              = 443
  type              = "HTTPS"
  resource_path     = "/"
  failure_threshold = "3"
  request_interval  = 30
  measure_latency   = true

  tags = {
    Name        = "${var.primary_domain}-https-healthcheck-us-west-2"
    Region      = "us-west-2"
    Environment = var.environment
  }
}

resource "aws_route53_health_check" "observer_eu_west_1" {
  region            = "eu-west-1"
  fqdn              = var.primary_domain
  port              = 443
  type              = "HTTPS"
  resource_path     = "/"
  failure_threshold = "3"
  request_interval  = 30
  measure_latency   = true

  tags = {
    Name        = "${var.primary_domain}-https-healthcheck-eu-west-1"
    Region      = "eu-west-1"
    Environment = var.environment
  }
}

# DNS Failover Configuration
resource "aws_route53_health_check" "primary_failover" {
  type              = "CALCULATED"
  child_health_threshold = 1
  child_healthchecks  = [
    aws_route53_health_check.primary_https.id,
    aws_route53_health_check.primary_http_redirect.id
  ]

  tags = {
    Name        = "${var.primary_domain}-failover-healthcheck"
    Environment = var.environment
  }
}

resource "aws_route53_record" "failover_backup" {
  count = var.enable_failover ? 1 : 0

  zone_id = aws_route53_zone.primary.id
  name    = var.primary_domain
  type    = "A"
  set_identifier = "backup-server"

  failover_routing_policy {
    type = "SECONDARY"
  }

  alias {
    name                   = aws_amplify_app.backup.default_domain
    zone_id                = aws_amplify_app.backup.default_sub_domain[0].hosted_zone_id
    evaluate_target_health = true
  }

  tags = {
    Name        = "${var.primary_domain}-failover-backup"
    Environment = var.environment
  }
}

# CloudWatch Log Group for Query Logging
resource "aws_cloudwatch_log_group" "dns_queries" {
  name              = "/aws/route53/dns-queries/${var.primary_domain}"
  retention_in_days = 30

  tags = {
    Name        = "DNS Query Logs"
    Environment = var.environment
  }
}

# Route 53 Query Logging Configuration
resource "aws_route53_query_log" "primary" {
  count = var.enable_query_logging ? 1 : 0

  name           = "${var.primary_domain}-query-logs"
  hosted_zone_id = aws_route53_zone.primary.id
  cloudwatch_logs_log_arn = aws_cloudwatch_log_group.dns_queries.arn
}

resource "aws_route53_query_log" "staging" {
  count = var.enable_query_logging ? 1 : 0

  name           = "${var.staging_domain}-query-logs"
  hosted_zone_id = aws_route53_zone.staging.id
  cloudwatch_logs_log_arn = aws_cloudwatch_log_group.dns_queries.arn
}

# Outputs

output "primary_a_record_fqdn" {
  description = "Primary domain A record FQDN"
  value       = aws_route53_record.primary_a[0].fqdn
}

output "primary_aaaa_record_fqdn" {
  description = "Primary domain AAAA record FQDN"
  value       = aws_route53_record.primary_aaaa[0].fqdn
}

output "staging_a_record_fqdn" {
  description = "Staging domain A record FQDN"
  value       = aws_route53_record.staging_a[0].fqdn
}

output "staging_aaaa_record_fqdn" {
  description = "Staging domain AAAA record FQDN"
  value       = aws_route53_record.staging_aaaa[0].fqdn
}

output "health_check_ids" {
  description = "Health check IDs"
  value = {
    primary_https        = aws_route53_health_check.primary_https.id
    primary_http_redirect = aws_route53_health_check.primary_http_redirect.id
    primary_failover     = aws_route53_health_check.primary_failover.id
    observers = {
      us_east_1  = aws_route53_health_check.observer_us_east_1.id
      us_west_2  = aws_route53_health_check.observer_us_west_2.id
      eu_west_1  = aws_route53_health_check.observer_eu_west_1.id
    }
  }
}

output "cloudwatch_log_group_name" {
  description = "CloudWatch log group name for DNS queries"
  value       = aws_cloudwatch_log_group.dns_queries.name
}

output "query_logging_enabled" {
  description = "Whether query logging is enabled"
  value       = var.enable_query_logging
}