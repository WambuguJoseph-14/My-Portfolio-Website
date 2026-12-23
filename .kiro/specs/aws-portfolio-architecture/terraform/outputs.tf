# Amplify Integration Outputs
# Joseph Wambugu Portfolio - AWS Deployment Architecture

output "amplify_app_id" {
  description = "Primary Amplify app ID"
  value       = aws_amplify_app.primary[0].app_id
}

output "amplify_app_arn" {
  description = "Primary Amplify app ARN"
  value       = aws_amplify_app.primary[0].arn
}

output "amplify_default_domain" {
  description = "Amplify default domain"
  value       = aws_amplify_app.primary[0].default_domain
}

output "amplify_branch_arn" {
  description = "Primary Amplify branch ARN"
  value       = aws_amplify_branch.primary[0].arn
}

output "staging_amplify_app_id" {
  description = "Staging Amplify app ID"
  value       = aws_amplify_app.staging[0].app_id
}

output "staging_amplify_default_domain" {
  description = "Staging Amplify default domain"
  value       = aws_amplify_app.staging[0].default_domain
}

output "github_oidc_provider_arn" {
  description = "GitHub OIDC Provider ARN"
  value       = aws_iam_open_id_connect_provider.github[0].arn
}

output "github_oidc_provider_url" {
  description = "GitHub OIDC Provider URL"
  value       = aws_iam_open_id_connect_provider.github[0].url
}

output "github_oidc_provider_thumbprint" {
  description = "GitHub OIDC Provider Thumbprint"
  value       = aws_iam_open_id_connect_provider.github[0].thumbprint_list[0]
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

output "acm_certificates" {
  description = "ACM certificate ARNs"
  value = {
    primary  = var.enable_acm_certificates ? aws_acm_certificate.primary[0].arn : null
    staging  = var.enable_acm_certificates ? aws_acm_certificate.staging[0].arn : null
    www      = var.enable_acm_certificates && var.enable_www_redirect ? aws_acm_certificate.www[0].arn : null
  }
}

output "route53_records" {
  description = "Route 53 record details for custom domains"
  value = {
    primary_a  = aws_route53_record.primary_a[0].fqdn
    primary_aaaa = aws_route53_record.primary_aaaa[0].fqdn
    www_cname  = var.enable_www_redirect ? aws_route53_record.www_cname[0].fqdn : null
    staging_a  = aws_route53_record.staging_a[0].fqdn
    staging_aaaa = aws_route53_record.staging_aaaa[0].fqdn
  }
}

output "domain_association_details" {
  description = "Domain association details"
  value = {
    primary  = var.enable_domain_association ? aws_amplify_domain_association.primary[0] : null
    staging  = var.enable_domain_association ? aws_amplify_domain_association.staging[0] : null
  }
}

output "domain_management_iam_roles" {
  description = "IAM role ARNs for domain management"
  value = {
    domain_management       = aws_iam_role.domain_management[0].arn
    github_domain_management = aws_iam_role.github_domain_management[0].arn
    amplify_domain_association = aws_iam_role.amplify_domain_association[0].arn
  }
}

output "domain_management_iam_policies" {
  description = "IAM policy ARNs for domain management"
  value = {
    acm_certificates             = aws_iam_policy.acm_certificates[0].arn
    route53_dns_validation       = aws_iam_policy.route53_dns_validation[0].arn
    amplify_domain_association   = aws_iam_policy.amplify_domain_association[0].arn
    ssl_redirect                 = aws_iam_policy.ssl_redirect[0].arn
  }
}

output "deployment_instructions" {
  description = "Deployment instructions"
  value = {
    primary_domain            = var.primary_domain
    staging_domain            = var.staging_domain
    amplify_app_url           = "https://console.aws.amazon.com/amplify/home?region=${var.region}#/${aws_amplify_app.primary[0].app_id}/branches"
    certificate_console_url   = "https://console.aws.amazon.com/acm/home?region=${var.region}#/certificates"
    route53_console_url       = "https://console.aws.amazon.com/route53/v2/hostedzones#"
  }
}