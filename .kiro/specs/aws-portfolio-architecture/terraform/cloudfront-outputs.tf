# CloudFront distribution outputs
output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID"
  value       = aws_cloudfront_distribution.portfolio.id
}

output "cloudfront_distribution_domain" {
  description = "CloudFront distribution domain name"
  value       = aws_cloudfront_distribution.portfolio.domain_name
}

output "cloudfront_distribution_arn" {
  description = "CloudFront distribution ARN"
  value       = aws_cloudfront_distribution.portfolio.arn
}

# WAF outputs
output "waf_web_acl_id" {
  description = "WAF Web ACL ID"
  value       = aws_wafv2_web_acl.portfolio.id
}

output "waf_web_acl_arn" {
  description = "WAF Web ACL ARN"
  value       = aws_wafv2_web_acl.portfolio.arn
}

# Logging outputs
output "cloudfront_log_bucket" {
  description = "CloudFront log bucket name"
  value       = aws_s3_bucket.cloudfront_logs.bucket
}

output "cloudfront_log_bucket_arn" {
  description = "CloudFront log bucket ARN"
  value       = aws_s3_bucket.cloudfront_logs.arn
}

# Cache policies outputs
output "static_assets_cache_policy_id" {
  description = "Static assets cache policy ID"
  value       = aws_cloudfront_cache_policy.static_assets.id
}

output "static_files_cache_policy_id" {
  description = "Static files cache policy ID"
  value       = aws_cloudfront_cache_policy.static_files.id
}

output "html_cache_policy_id" {
  description = "HTML cache policy ID"
  value       = aws_cloudfront_cache_policy.html.id
}

# Response headers policies outputs
output "security_headers_policy_id" {
  description = "Security headers policy ID"
  value       = aws_cloudfront_response_headers_policy.security.id
}

output "static_assets_headers_policy_id" {
  description = "Static assets headers policy ID"
  value       = aws_cloudfront_response_headers_policy.static_assets.id
}

output "static_files_headers_policy_id" {
  description = "Static files headers policy ID"
  value       = aws_cloudfront_response_headers_policy.static_files.id
}

output "html_headers_policy_id" {
  description = "HTML headers policy ID"
  value       = aws_cloudfront_response_headers_policy.html.id
}

# Real-time logs outputs
output "realtime_log_config_id" {
  description = "Real-time log configuration ID"
  value       = aws_cloudfront_realtime_log_config.portfolio.id
}

output "realtime_log_config_arn" {
  description = "Real-time log configuration ARN"
  value       = aws_cloudfront_realtime_log_config.portfolio.arn
}

# Field-level encryption outputs
output "field_level_encryption_config_id" {
  description = "Field-level encryption configuration ID"
  value       = aws_cloudfront_field_level_encryption_config.portfolio.id
}

output "field_level_encryption_profile_id" {
  description = "Field-level encryption profile ID"
  value       = aws_cloudfront_field_level_encryption_profile.portfolio.id
}