# Variables for AWS Portfolio Architecture - Amplify Integration
# Joseph Wambugu Portfolio - AWS Deployment Architecture

variable "account_id" {
  description = "AWS Account ID where resources will be deployed"
  type        = string
}

variable "region" {
  description = "AWS Region for deployment"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Deployment environment (production, staging, development)"
  type        = string
  default     = "production"
  validation {
    condition     = contains(["production", "staging", "development"], var.environment)
    error_message = "Environment must be one of: production, staging, development."
  }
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
  description = "GitHub branch for production deployment"
  type        = string
  default     = "main"
}

variable "staging_branch" {
  description = "GitHub branch for staging deployment"
  type        = string
  default     = "staging"
}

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

variable "enable_github_oidc" {
  description = "Enable GitHub OIDC provider for authentication"
  type        = bool
  default     = true
}

variable "enable_amplify_app" {
  description = "Enable Amplify app creation"
  type        = bool
  default     = true
}

variable "enable_webhook" {
  description = "Enable GitHub webhook for automatic deployments"
  type        = bool
  default     = true
}

variable "enable_domain_association" {
  description = "Enable custom domain association with Amplify"
  type        = bool
  default     = false
}

variable "enable_branch_protection" {
  description = "Enable branch protection rules in GitHub"
  type        = bool
  default     = true
}

variable "amplify_artifacts_bucket_name" {
  description = "S3 bucket name for Amplify artifacts"
  type        = string
  default     = ""
}

variable "cloudfront_distribution_id" {
  description = "CloudFront distribution ID for cache invalidation"
  type        = string
  default     = ""
}

variable "hosted_zone_id" {
  description = "Route 53 hosted zone ID for DNS validation"
  type        = string
  default     = ""
}

variable "enable_monitoring" {
  description = "Enable CloudWatch monitoring"
  type        = bool
  default     = true
}

variable "enable_security_scanning" {
  description = "Enable security scanning in CI/CD pipeline"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags for AWS resources"
  type        = map(string)
  default     = {}
}

locals {
  common_tags = merge({
    Environment   = var.environment
    Application   = "joseph-wambugu-portfolio"
    Owner         = "Joseph Wambugu"
    Repository    = "${var.github_owner}/${var.github_repo}"
    CostCenter    = "Portfolio-Website"
    ManagedBy     = "Terraform"
  }, var.tags)
}