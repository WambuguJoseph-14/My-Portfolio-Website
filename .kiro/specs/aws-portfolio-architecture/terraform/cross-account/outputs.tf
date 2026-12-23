# Terraform outputs for cross-account access configuration

output "portfolio_admin_group_arn" {
  description = "ARN of the Portfolio Administrators IAM group"
  value       = aws_iam_group.portfolio_admin.arn
}

output "portfolio_admin_group_name" {
  description = "Name of the Portfolio Administrators IAM group"
  value       = aws_iam_group.portfolio_admin.name
}

output "cross_account_deployment_role_arn" {
  description = "ARN of the cross-account deployment role"
  value       = var.enable_cross_account ? aws_iam_role.cross_account_deployment[0].arn : null
}

output "cross_account_monitoring_role_arn" {
  description = "ARN of the cross-account monitoring role"
  value       = var.enable_cross_account ? aws_iam_role.cross_account_monitoring[0].arn : null
}

output "scp_policy_arn" {
  description = "ARN of the service control policy"
  value       = var.enable_organizations ? aws_organizations_policy.portfolio_scp[0].arn : null
}

output "organizational_unit_id" {
  description = "ID of the portfolio organizational unit"
  value       = var.enable_organizations ? aws_organizations_organizational_unit.portfolio_ou[0].id : null
}

output "cross_account_assume_role_commands" {
  description = "AWS CLI commands to assume cross-account roles"
  value = {
    deployment = var.enable_cross_account ? "aws sts assume-role --role-arn ${aws_iam_role.cross_account_deployment[0].arn} --external-id ${var.external_id} --role-session-name DeploymentSession" : null
    monitoring = var.enable_cross_account ? "aws sts assume-role --role-arn ${aws_iam_role.cross_account_monitoring[0].arn} --role-session-name MonitoringSession" : null
  }
}