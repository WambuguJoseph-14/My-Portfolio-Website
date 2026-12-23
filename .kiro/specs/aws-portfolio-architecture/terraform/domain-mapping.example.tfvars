# Domain Mapping Configuration Example
# Copy this file to domain-mapping.tfvars and update with your values

# Domain Configuration
primary_domain            = "josephwambugu.com"
staging_domain            = "staging.josephwambugu.com"
www_domain                = "www.josephwambugu.com"

# Environment
environment               = "production"

# Feature Flags
enable_acm_certificates   = true
enable_domain_association = true
enable_ssl_redirect       = true
enable_www_redirect       = true

# Certificate Settings
certificate_wait_timeout  = "30m"

# Route 53 Hosted Zone IDs (optional - if not provided, Terraform creates them)
hosted_zone_id            = "Z1234567890ABC"  # Primary hosted zone ID
staging_hosted_zone_id    = "Z0987654321XYZ"  # Staging hosted zone ID

# Amplify App ID (optional - if not provided, Terraform creates it)
amplify_app_id            = ""

# GitHub Configuration
github_owner              = "WambuguJoseph-14"
github_repo               = "My-Portfolio-Website"
github_branch             = "main"
staging_branch            = "staging"

# AWS Configuration
account_id                = "123456789012"
region                    = "us-east-1"