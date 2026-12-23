# Route 53 Health Check Configuration
# This module implements comprehensive health checks for the portfolio website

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

variable "enable_health_checks" {
  description = "Enable health checks"
  type        = bool
  default     = true
}

variable "health_check_regions" {
  description = "Regions for health checks"
  type        = list(string)
  default     = ["us-east-1", "us-west-2", "eu-west-1", "ap-southeast-1"]
}

variable "enable_failover" {
  description = "Enable DNS failover"
  type        = bool
  default     = true
}

variable "health_check_port" {
  description = "Port for health checks"
  type        = number
  default     = 443
}

variable "resource_path" {
  description = "Resource path for health checks"
  type        = string
  default     = "/"
}

variable "failure_threshold" {
  description = "Number of consecutive failures before health check fails"
  type        = number
  default     = 3
}

variable "request_interval" {
  description = "Time between health checks in seconds"
  type        = number
  default     = 30
}

# HTTPS Health Check - Primary Domain
resource "aws_route53_health_check" "primary_https" {
  count = var.enable_health_checks ? 1 : 0

  fqdn              = var.primary_domain
  port              = var.health_check_port
  type              = "HTTPS"
  resource_path     = var.resource_path
  failure_threshold = var.failure_threshold
  request_interval  = var.request_interval
  enable_sni        = true

  tags = {
    Name        = "${var.primary_domain}-https-healthcheck"
    Environment = var.environment
    Type        = "primary"
  }
}

# HTTP Health Check - Primary Domain (for redirect verification)
resource "aws_route53_health_check" "primary_http" {
  count = var.enable_health_checks ? 1 : 0

  fqdn              = var.primary_domain
  port              = 80
  type              = "HTTP"
  resource_path     = var.resource_path
  failure_threshold = var.failure_threshold
  request_interval  = var.request_interval

  tags = {
    Name        = "${var.primary_domain}-http-healthcheck"
    Environment = var.environment
    Type        = "primary-redirect"
  }
}

# HTTP to HTTPS Redirect Health Check
resource "aws_route53_health_check" "primary_http_redirect" {
  count = var.enable_health_checks ? 1 : 0

  fqdn              = var.primary_domain
  port              = 80
  type              = "HTTP"
  resource_path     = var.resource_path
  failure_threshold = var.failure_threshold
  request_interval  = var.request_interval
  child_health_threshold = 1

  tags = {
    Name        = "${var.primary_domain}-http-to-https-redirect-healthcheck"
    Environment = var.environment
    Type        = "redirect"
  }
}

# Multi-Region Health Check Observers
resource "aws_route53_health_check" "observer_us_east_1" {
  count = var.enable_health_checks && contains(var.health_check_regions, "us-east-1") ? 1 : 0

  region            = "us-east-1"
  fqdn              = var.primary_domain
  port              = var.health_check_port
  type              = "HTTPS"
  resource_path     = var.resource_path
  failure_threshold = var.failure_threshold
  request_interval  = var.request_interval
  measure_latency   = true

  tags = {
    Name        = "${var.primary_domain}-https-healthcheck-us-east-1"
    Region      = "us-east-1"
    Environment = var.environment
    Type        = "observer"
  }
}

resource "aws_route53_health_check" "observer_us_west_2" {
  count = var.enable_health_checks && contains(var.health_check_regions, "us-west-2") ? 1 : 0

  region            = "us-west-2"
  fqdn              = var.primary_domain
  port              = var.health_check_port
  type              = "HTTPS"
  resource_path     = var.resource_path
  failure_threshold = var.failure_threshold
  request_interval  = var.request_interval
  measure_latency   = true

  tags = {
    Name        = "${var.primary_domain}-https-healthcheck-us-west-2"
    Region      = "us-west-2"
    Environment = var.environment
    Type        = "observer"
  }
}

resource "aws_route53_health_check" "observer_eu_west_1" {
  count = var.enable_health_checks && contains(var.health_check_regions, "eu-west-1") ? 1 : 0

  region            = "eu-west-1"
  fqdn              = var.primary_domain
  port              = var.health_check_port
  type              = "HTTPS"
  resource_path     = var.resource_path
  failure_threshold = var.failure_threshold
  request_interval  = var.request_interval
  measure_latency   = true

  tags = {
    Name        = "${var.primary_domain}-https-healthcheck-eu-west-1"
    Region      = "eu-west-1"
    Environment = var.environment
    Type        = "observer"
  }
}

resource "aws_route53_health_check" "observer_ap_southeast_1" {
  count = var.enable_health_checks && contains(var.health_check_regions, "ap-southeast-1") ? 1 : 0

  region            = "ap-southeast-1"
  fqdn              = var.primary_domain
  port              = var.health_check_port
  type              = "HTTPS"
  resource_path     = var.resource_path
  failure_threshold = var.failure_threshold
  request_interval  = var.request_interval
  measure_latency   = true

  tags = {
    Name        = "${var.primary_domain}-https-healthcheck-ap-southeast-1"
    Region      = "ap-southeast-1"
    Environment = var.environment
    Type        = "observer"
  }
}

# DNS Failover Health Check (Calculated)
resource "aws_route53_health_check" "primary_failover" {
  count = var.enable_failover ? 1 : 0

  type              = "CALCULATED"
  child_health_threshold = var.failure_threshold
  child_healthchecks  = [
    aws_route53_health_check.primary_https[0].id,
    aws_route53_health_check.primary_http[0].id
  ]

  tags = {
    Name        = "${var.primary_domain}-failover-healthcheck"
    Environment = var.environment
    Type        = "failover"
  }
}

# Staging HTTPS Health Check
resource "aws_route53_health_check" "staging_https" {
  count = var.enable_health_checks ? 1 : 0

  fqdn              = var.staging_domain
  port              = var.health_check_port
  type              = "HTTPS"
  resource_path     = var.resource_path
  failure_threshold = var.failure_threshold
  request_interval  = var.request_interval
  enable_sni        = true

  tags = {
    Name        = "${var.staging_domain}-https-healthcheck"
    Environment = var.environment
    Type        = "staging"
  }
}

# Staging Failover Health Check
resource "aws_route53_health_check" "staging_failover" {
  count = var.enable_failover ? 1 : 0

  type              = "CALCULATED"
  child_health_threshold = var.failure_threshold
  child_healthchecks  = [
    aws_route53_health_check.staging_https[0].id
  ]

  tags = {
    Name        = "${var.staging_domain}-failover-healthcheck"
    Environment = var.environment
    Type        = "staging-failover"
  }
}

# CloudWatch Alarms for Health Check Failures
resource "aws_cloudwatch_metric_alarm" "primary_https_failure" {
  count = var.enable_health_checks ? 1 : 0

  alarm_name          = "Route53-Primary-HTTPS-Failure"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  metric_name         = "HealthCheckStatus"
  namespace           = "AWS/Route53"
  period              = 60
  statistic           = "Average"
  threshold           = 1
  alarm_description   = "This metric monitors the health of primary HTTPS endpoint"

  dimensions = {
    HealthCheckId = aws_route53_health_check.primary_https[0].id
  }

  actions = [
    "arn:aws:sns:us-east-1:123456789012:notifications"
  ]

  tags = {
    Name        = "Route53-Primary-HTTPS-Failure"
    Environment = var.environment
  }
}

resource "aws_cloudwatch_metric_alarm" "primary_latency_high" {
  count = var.enable_health_checks ? 1 : 0

  alarm_name          = "Route53-Primary-Latency-High"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "Latency"
  namespace           = "AWS/Route53"
  period              = 60
  statistic           = "Average"
  threshold           = 200
  alarm_description   = "This metric monitors latency of primary endpoint (threshold: 200ms)"

  dimensions = {
    HealthCheckId = aws_route53_health_check.primary_https[0].id
  }

  actions = [
    "arn:aws:sns:us-east-1:123456789012:notifications"
  ]

  tags = {
    Name        = "Route53-Primary-Latency-High"
    Environment = var.environment
  }
}

# Outputs

output "health_check_ids" {
  description = "Map of health check IDs"
  value = {
    primary_https      = var.enable_health_checks && length(aws_route53_health_check.primary_https) > 0 ? aws_route53_health_check.primary_https[0].id : null
    primary_http       = var.enable_health_checks && length(aws_route53_health_check.primary_http) > 0 ? aws_route53_health_check.primary_http[0].id : null
    primary_http_redirect = var.enable_health_checks && length(aws_route53_health_check.primary_http_redirect) > 0 ? aws_route53_health_check.primary_http_redirect[0].id : null
    primary_failover   = var.enable_failover && length(aws_route53_health_check.primary_failover) > 0 ? aws_route53_health_check.primary_failover[0].id : null
    staging_https      = var.enable_health_checks && length(aws_route53_health_check.staging_https) > 0 ? aws_route53_health_check.staging_https[0].id : null
    staging_failover   = var.enable_failover && length(aws_route53_health_check.staging_failover) > 0 ? aws_route53_health_check.staging_failover[0].id : null
    observers = {
      us_east_1  = var.enable_health_checks && contains(var.health_check_regions, "us-east-1") && length(aws_route53_health_check.observer_us_east_1) > 0 ? aws_route53_health_check.observer_us_east_1[0].id : null
      us_west_2  = var.enable_health_checks && contains(var.health_check_regions, "us-west-2") && length(aws_route53_health_check.observer_us_west_2) > 0 ? aws_route53_health_check.observer_us_west_2[0].id : null
      eu_west_1  = var.enable_health_checks && contains(var.health_check_regions, "eu-west-1") && length(aws_route53_health_check.observer_eu_west_1) > 0 ? aws_route53_health_check.observer_eu_west_1[0].id : null
      ap_southeast_1 = var.enable_health_checks && contains(var.health_check_regions, "ap-southeast-1") && length(aws_route53_health_check.observer_ap_southeast_1) > 0 ? aws_route53_health_check.observer_ap_southeast_1[0].id : null
    }
  }
}

output "cloudwatch_alarms" {
  description = "CloudWatch alarm names for health checks"
  value = {
    primary_https_failure = var.enable_health_checks ? aws_cloudwatch_metric_alarm.primary_https_failure[0].name : null
    primary_latency_high = var.enable_health_checks ? aws_cloudwatch_metric_alarm.primary_latency_high[0].name : null
  }
}