# Amplify Integration - Main Configuration
# Joseph Wambugu Portfolio - AWS Deployment Architecture
# Task 4.3: Set up custom domain mapping with ACM certificates and domain associations

variable "account_id" {
  description = "AWS Account ID"
  type        = string
}

variable "region" {
  description = "AWS Region"
  type        = string
  default     = "us-east-1"
}

variable "github_owner" {
  description = "GitHub repository owner"
  type        = string
  default     = "WambuguJoseph-14"
}

variable "github_repo" {
  description = "GitHub repository name"
  type        = string
  default     = "My-Portfolio-Website"
}

variable "github_branch" {
  description = "GitHub branch for production"
  type        = string
  default     = "main"
}

variable "staging_branch" {
  description = "GitHub branch for staging"
  type        = string
  default     = "staging"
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

variable "www_domain" {
  description = "WWW subdomain"
  type        = string
  default     = "www.josephwambugu.com"
}

variable "enable_github_oidc" {
  description = "Enable GitHub OIDC provider"
  type        = bool
  default     = true
}

variable "enable_amplify_app" {
  description = "Enable Amplify app creation"
  type        = bool
  default     = true
}

variable "enable_webhook" {
  description = "Enable GitHub webhook"
  type        = bool
  default     = true
}

variable "enable_acm_certificates" {
  description = "Enable ACM certificate creation"
  type        = bool
  default     = true
}

variable "enable_domain_association" {
  description = "Enable custom domain association"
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

variable "amplify_app_id" {
  description = "Existing Amplify app ID (optional, for domain association)"
  type        = string
  default     = ""
}

locals {
  common_tags = {
    Environment   = var.environment
    Application   = "joseph-wambugu-portfolio"
    Owner         = "Joseph Wambugu"
    Repository    = "${var.github_owner}/${var.github_repo}"
    CostCenter    = "Portfolio-Website"
    ManagedBy     = "Terraform"
  }
  
  primary_app_name = "${var.primary_domain}-portfolio"
  staging_app_name = "${var.staging_domain}-portfolio"
}

# Amplify App Resource - Production
resource "aws_amplify_app" "primary" {
  count = var.enable_amplify_app ? 1 : 0

  name         = local.primary_app_name
  description  = "Joseph Wambugu Portfolio Website - Primary"
  repository   = "https://github.com/${var.github_owner}/${var.github_repo}"
  platform     = "WEB"
  build_spec   = file("${path.module}/build-spec.yml")

  custom_rules {
    source = "</^[^.]+$|\\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|ttf)$)/^/.+>"
    target = "/index.html"
    status = "200"
  }

  custom_rules {
    source = "</^[^.]+$|\\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|ttf)$)/^/.+>"
    target = "/index.html"
    status = "404-200"
  }

  environment_variables = {
    NODE_ENV                  = "production"
    NPM_CONFIG_LEGACY_PEER_DEPS = "true"
    AMPLIFY_BRANCH            = var.github_branch
  }

  tags = merge(local.common_tags, {
    Type = "production"
  })
}

# Amplify Branch for Production
resource "aws_amplify_branch" "primary" {
  count = var.enable_amplify_app ? 1 : 0

  app_id      = aws_amplify_app.primary[0].app_id
  branch_name = var.github_branch
  description = "Production branch for ${var.primary_domain}"
  stage       = "PRODUCTION"
  enable_auto_build = true
  enable_pull_request_preview = true
  pull_request_environment_name = "AMPLIFY_PULL_REQUEST"

  environment_variables = {
    NODE_ENV = "production"
    AMPLIFY_BRANCH = var.github_branch
  }

  tags = merge(local.common_tags, {
    Type = "production"
  })
}

# Amplify App for Staging
resource "aws_amplify_app" "staging" {
  count = var.enable_amplify_app ? 1 : 0

  name         = local.staging_app_name
  description  = "Joseph Wambugu Portfolio Website - Staging"
  repository   = "https://github.com/${var.github_owner}/${var.github_repo}"
  platform     = "WEB"
  build_spec   = file("${path.module}/build-spec.yml")

  environment_variables = {
    NODE_ENV                  = "staging"
    NPM_CONFIG_LEGACY_PEER_DEPS = "true"
    AMPLIFY_BRANCH            = var.staging_branch
  }

  tags = merge(local.common_tags, {
    Type = "staging"
  })
}

# Amplify Branch for Staging
resource "aws_amplify_branch" "staging" {
  count = var.enable_amplify_app ? 1 : 0

  app_id      = aws_amplify_app.staging[0].app_id
  branch_name = var.staging_branch
  description = "Staging branch for ${var.staging_domain}"
  stage       = "STAGING"
  enable_auto_build = true
  enable_pull_request_preview = true

  environment_variables = {
    NODE_ENV = "staging"
    AMPLIFY_BRANCH = var.staging_branch
  }

  tags = merge(local.common_tags, {
    Type = "staging"
  })
}

# GitHub OIDC Provider
resource "aws_iam_open_id_connect_provider" "github" {
  count = var.enable_github_oidc ? 1 : 0

  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com", "graph.microsoft.com", "api.github.com"]
  thumbprint_list = ["A031C46782E6E6C662C2C87C76DA9D1DB1256FA0"]

  tags = merge(local.common_tags, {
    Provider = "GitHub"
  })
}

# GitHub Webhook Configuration
resource "null_resource" "github_webhook" {
  count = var.enable_webhook ? 1 : 0

  triggers = {
    repo        = "${var.github_owner}/${var.github_repo}"
    amplify_app = aws_amplify_app.primary[0].app_id
  }

  provisioner "local-exec" {
    command = <<EOT
      echo "=== GitHub Webhook Setup Instructions ==="
      echo ""
      echo "1. Go to GitHub repository: ${var.github_owner}/${var.github_repo}"
      echo "2. Navigate to Settings > Webhooks > Add webhook"
      echo "3. Configure the following:"
      echo "   - Payload URL: https://amplify.amazonaws.com/webhook"
      echo "   - Content type: application/json"
      echo "   - Secret: openssl rand -hex 20"
      echo "   - Events: 'Just the push event'"
      echo ""
      echo "Or use GitHub CLI:"
      echo 'gh repo set-webhook amplify --event push --payload-url "https://amplify.amazonaws.com/webhook" --secret "$(openssl rand -hex 20)"'
      echo ""
      echo "Amplify App IDs:"
      echo "  Primary: ${aws_amplify_app.primary[0].app_id}"
      echo "  Staging: ${aws_amplify_app.staging[0].app_id}"
      echo ""
      echo "Domains:"
      echo "  Primary: ${var.primary_domain}"
      echo "  Staging: ${var.staging_domain}"
      echo "  WWW: ${var.www_domain}"
    EOT
  }
}

# Infrastructure Outputs
output "amplify_app_id" {
  description = "Primary Amplify app ID"
  value       = var.enable_amplify_app ? aws_amplify_app.primary[0].app_id : null
}

output "amplify_app_arn" {
  description = "Primary Amplify app ARN"
  value       = var.enable_amplify_app ? aws_amplify_app.primary[0].arn : null
}

output "amplify_default_domain" {
  description = "Amplify default domain"
  value       = var.enable_amplify_app ? aws_amplify_app.primary[0].default_domain : null
}

output "amplify_branch_arn" {
  description = "Primary Amplify branch ARN"
  value       = var.enable_amplify_app ? aws_amplify_branch.primary[0].arn : null
}

output "staging_amplify_app_id" {
  description = "Staging Amplify app ID"
  value       = var.enable_amplify_app ? aws_amplify_app.staging[0].app_id : null
}

output "staging_amplify_default_domain" {
  description = "Staging Amplify default domain"
  value       = var.enable_amplify_app ? aws_amplify_app.staging[0].default_domain : null
}

output "github_oidc_provider_arn" {
  description = "GitHub OIDC Provider ARN"
  value       = var.enable_github_oidc ? aws_iam_open_id_connect_provider.github[0].arn : null
}

output "github_oidc_provider_url" {
  description = "GitHub OIDC Provider URL"
  value       = var.enable_github_oidc ? aws_iam_open_id_connect_provider.github[0].url : null
}

output "github_oidc_provider_thumbprint" {
  description = "GitHub OIDC Provider Thumbprint"
  value       = var.enable_github_oidc ? aws_iam_open_id_connect_provider.github[0].thumbprint_list[0] : null
}

output "custom_domain_configuration" {
  description = "Custom domain mapping configuration"
  value = {
    primary_domain            = var.primary_domain
    staging_domain            = var.staging_domain
    www_domain                = var.www_domain
    enable_acm_certificates   = var.enable_acm_certificates
    enable_domain_association = var.enable_domain_association
    enable_ssl_redirect       = var.enable_ssl_redirect
    enable_www_redirect       = var.enable_www_redirect
  }
}