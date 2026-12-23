# Amplify Integration for Route 53 DNS Records
# This module provides Amplify configuration for Route 53 integration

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

variable "enable_ampify_app" {
  description = "Enable Amplify app creation"
  type        = bool
  default     = true
}

# Primary Amplify App
resource "aws_amplify_app" "primary" {
  count = var.enable_ampify_app ? 1 : 0

  name         = "${var.primary_domain}-app"
  description  = "Primary Amplify app for ${var.primary_domain}"
  repository   = "https://github.com/${var.github_owner}/${var.github_repo}"
  platform     = "WEB"
  custom_rules = [
    {
      source = "</^[^.]+$|\\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|ttf)$)/^/.+>"
      target = "/index.html"
      status = "200"
    },
    {
      source = "</^[^.]+$|\\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|ttf)$)/^/.+>"
      target = "/index.html"
      status = "404-200"
    }
  ]

  build_spec = <<EOF
version: 1
frontend:
  phases:
    preBuild:
      commands:
        - npm ci
    build:
      commands:
        - npm run build
  artifacts:
    baseDirectory: dist
    files:
      - '**/*'
  cache:
    paths:
      - node_modules/**/*
EOF

  tags = {
    Name        = "${var.primary_domain}-amplify-app"
    Environment = var.environment
    Type        = "production"
  }
}

# Primary Amplify Branch
resource "aws_amplify_branch" "primary" {
  count = var.enable_ampify_app ? 1 : 0

  app_id      = aws_amplify_app.primary[0].app_id
  branch_name = var.github_branch
  description = "Production branch for ${var.primary_domain}"
  enable_auto_build = true
  enable_pull_request_preview = true
  environment_variables = {
    NODE_ENV = "production"
    NPM_CONFIG_LEGACY_PEER_DEPS = "true"
  }

  tags = {
    Name        = "${var.primary_domain}-${var.github_branch}-branch"
    Environment = var.environment
    Type        = "production"
  }
}

# Staging Amplify App
resource "aws_amplify_app" "staging" {
  count = var.enable_ampify_app ? 1 : 0

  name         = "${var.staging_domain}-app"
  description  = "Staging Amplify app for ${var.staging_domain}"
  repository   = "https://github.com/${var.github_owner}/${var.github_repo}"
  platform     = "WEB"
  custom_rules = [
    {
      source = "</^[^.]+$|\\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|ttf)$)/^/.+>"
      target = "/index.html"
      status = "200"
    },
    {
      source = "</^[^.]+$|\\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|ttf)$)/^/.+>"
      target = "/index.html"
      status = "404-200"
    }
  ]

  build_spec = <<EOF
version: 1
frontend:
  phases:
    preBuild:
      commands:
        - npm ci
    build:
      commands:
        - npm run build:staging
  artifacts:
    baseDirectory: dist
    files:
      - '**/*'
  cache:
    paths:
      - node_modules/**/*
EOF

  tags = {
    Name        = "${var.staging_domain}-amplify-app"
    Environment = var.environment
    Type        = "staging"
  }
}

# Staging Amplify Branch
resource "aws_amplify_branch" "staging" {
  count = var.enable_ampify_app ? 1 : 0

  app_id      = aws_amplify_app.staging[0].app_id
  branch_name = var.staging_branch
  description = "Staging branch for ${var.staging_domain}"
  enable_auto_build = true
  enable_pull_request_preview = true
  environment_variables = {
    NODE_ENV = "staging"
    NPM_CONFIG_LEGACY_PEER_DEPS = "true"
  }

  tags = {
    Name        = "${var.staging_domain}-${var.staging_branch}-branch"
    Environment = var.environment
    Type        = "staging"
  }
}

# Backup Amplify App (for failover)
resource "aws_amplify_app" "backup" {
  count = var.enable_ampify_app ? 1 : 0

  name         = "${var.primary_domain}-backup"
  description  = "Backup Amplify app for failover"
  repository   = "https://github.com/${var.github_owner}/${var.github_repo}"
  platform     = "WEB"
  custom_rules = [
    {
      source = "</^[^.]+$|\\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|ttf)$)/^/.+>"
      target = "/index.html"
      status = "200"
    }
  ]

  build_spec = <<EOF
version: 1
frontend:
  phases:
    preBuild:
      commands:
        - npm ci
    build:
      commands:
        - npm run build
  artifacts:
    baseDirectory: dist
    files:
      - '**/*'
  cache:
    paths:
      - node_modules/**/*
EOF

  tags = {
    Name        = "${var.primary_domain}-backup-app"
    Environment = var.environment
    Type        = "failover"
  }
}

# Backup Amplify Branch
resource "aws_amplify_branch" "backup" {
  count = var.enable_ampify_app ? 1 : 0

  app_id      = aws_amplify_app.backup[0].app_id
  branch_name = "backup"
  description = "Backup branch for failover"
  enable_auto_build = false
  environment_variables = {
    NODE_ENV = "production"
  }

  tags = {
    Name        = "${var.primary_domain}-backup-branch"
    Environment = var.environment
    Type        = "failover"
  }
}

# Outputs

output "primary_amplify_app_id" {
  description = "Primary Amplify app ID"
  value       = var.enable_ampify_app ? aws_amplify_app.primary[0].app_id : null
}

output "primary_amplify_app_arn" {
  description = "Primary Amplify app ARN"
  value       = var.enable_ampify_app ? aws_amplify_app.primary[0].arn : null
}

output "primary_amplify_default_domain" {
  description = "Primary Amplify default domain"
  value       = var.enable_ampify_app ? aws_amplify_app.primary[0].default_domain : null
}

output "primary_amplify_branch_arn" {
  description = "Primary Amplify branch ARN"
  value       = var.enable_ampify_app ? aws_amplify_branch.primary[0].arn : null
}

output "staging_amplify_app_id" {
  description = "Staging Amplify app ID"
  value       = var.enable_ampify_app ? aws_amplify_app.staging[0].app_id : null
}

output "staging_amplify_default_domain" {
  description = "Staging Amplify default domain"
  value       = var.enable_ampify_app ? aws_amplify_app.staging[0].default_domain : null
}

output "backup_amplify_app_id" {
  description = "Backup Amplify app ID"
  value       = var.enable_ampify_app ? aws_amplify_app.backup[0].app_id : null
}

output "backup_amplify_default_domain" {
  description = "Backup Amplify default domain"
  value       = var.enable_ampify_app ? aws_amplify_app.backup[0].default_domain : null
}