# GitHub Amplify Connection Configuration
# Joseph Wambugu Portfolio - AWS Deployment Architecture
# Task 4.1: Connect GitHub repository to Amplify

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
  description = "Enable GitHub webhook for automatic deployments"
  type        = bool
  default     = true
}

# GitHub OIDC Provider Configuration
resource "aws_iam_open_id_connect_provider" "github" {
  count = var.enable_github_oidc ? 1 : 0

  url = "https://token.actions.githubusercontent.com"

  client_id_list = [
    "sts.amazonaws.com",
    "graph.microsoft.com",
    "api.github.com"
  ]

  thumbprint_list = ["A031C46782E6E6C662C2C87C76DA9D1DB1256FA0"]

  tags = {
    Name        = "github-oidc-provider"
    Repository  = "${var.github_owner}/${var.github_repo}"
    Environment = "production"
  }
}

# GitHub Webhook for Amplify
resource "aws_codebuild_webhook" "amplify" {
  count = var.enable_webhook ? 1 : 0

  project_name = aws_amplify_app.primary[0].name

  filter {
    type  = "EVENT"
    value = "PUSH"
  }

  filter {
    type  = "EVENT"
    value = "PULL_REQUEST_CREATED"
  }

  filter {
    type  = "EVENT"
    value = "PULL_REQUEST_UPDATED"
  }

  filter {
    type  = "EVENT"
    value = "PULL_REQUEST_MERGED"
  }
}

# GitHub Repository Webhook (for external webhook management)
resource "null_resource" "github_webhook" {
  count = var.enable_webhook ? 1 : 0

  triggers = {
    repo        = "${var.github_owner}/${var.github_repo}"
    amplify_app = aws_amplify_app.primary[0].app_id
  }

  provisioner "local-exec" {
    command = <<EOT
      # GitHub Webhook Configuration for Amplify
      # This webhook connects GitHub repository to Amplify for automatic deployments
      
      echo "=== GitHub Amplify Webhook Configuration ==="
      echo "Repository: ${var.github_owner}/${var.github_repo}"
      echo "Amplify App ID: ${aws_amplify_app.primary[0].app_id}"
      echo ""
      echo "To manually configure the webhook:"
      echo "1. Go to GitHub repository Settings > Webhooks"
      echo "2. Click 'Add webhook'"
      echo "3. Set Payload URL: https://amplify.amazonaws.com/webhook"
      echo "4. Set Content type: application/json"
      echo "5. Set Secret: Generate a secure secret key"
      echo "6. Select events: 'Just the push event'"
      echo ""
      echo "Alternatively, use the GitHub CLI:"
      echo 'gh repo set-webhook amplify --event push --payload-url "https://amplify.amazonaws.com/webhook" --secret "$(openssl rand -hex 20)"'
    EOT
  }
}

# Terraform Module for GitHub-Amplify Integration
module "github_amplify_integration" {
  source = "./terraform/amplify-integration"

  providers = {
    aws = aws
  }

  depends_on = [
    aws_iam_open_id_connect_provider.github
  ]
}

# Outputs

output "github_oidc_provider_arn" {
  description = "ARN of the GitHub OIDC Provider"
  value       = var.enable_github_oidc ? aws_iam_open_id_connect_provider.github[0].arn : null
}

output "github_oidc_provider_url" {
  description = "URL of the GitHub OIDC Provider"
  value       = var.enable_github_oidc ? aws_iam_open_id_connect_provider.github[0].url : null
}

output "amplify_webhook_id" {
  description = "ID of the Amplify CodeBuild webhook"
  value       = var.enable_webhook ? aws_codebuild_webhook.amplify[0].id : null
}

output "amplify_webhook_url" {
  description = "URL of the Amplify webhook"
  value       = var.enable_webhook ? aws_codebuild_webhook.amplify[0].url : null
}

output "github_webhook_manual_instructions" {
  description = "Manual webhook configuration instructions"
  value       = "See null_resource.github_webhook for manual webhook setup instructions"
}

output "amplify_app_id" {
  description = "Amplify App ID for integration"
  value       = aws_amplify_app.primary[0].app_id
}

output "amplify_app_arn" {
  description = "Amplify App ARN for integration"
  value       = aws_amplify_app.primary[0].arn
}

output "amplify_default_domain" {
  description = "Amplify default domain"
  value       = aws_amplify_app.primary[0].default_domain
}