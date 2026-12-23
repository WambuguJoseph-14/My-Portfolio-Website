# Example Terraform Variables
# Joseph Wambugu Portfolio - AWS Deployment Architecture
# Copy this file to terraform.tfvars and update with your values

# AWS Configuration
account_id  = "123456789012"
region      = "us-east-1"

# Deployment Environment
environment = "production"

# GitHub Repository Configuration
github_owner  = "WambuguJoseph-14"
github_repo   = "My-Portfolio-Website"
github_branch = "main"
staging_branch = "staging"

# Domain Configuration
primary_domain   = "josephwambugu.com"
staging_domain   = "staging.josephwambugu.com"

# Feature Flags
enable_github_oidc           = true
enable_amplify_app           = true
enable_webhook               = true
enable_domain_association    = false
enable_branch_protection     = true
enable_monitoring            = true
enable_security_scanning     = true

# Optional Configurations
# amplify_artifacts_bucket_name = "amplify-deployment-state-joseph-wambugu"
# cloudfront_distribution_id    = "E1234567890ABC"
# hosted_zone_id                = "Z1234567890ABC"

# Additional Tags
tags = {
  Project     = "Joseph Wambugu Portfolio"
  Owner       = "Joseph Wambugu"
  CostCenter  = "Portfolio-Website"
  ManagedBy   = "Terraform"
}