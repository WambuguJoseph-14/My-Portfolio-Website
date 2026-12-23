# Cross-Account Access Terraform Module

This module configures cross-account access for AWS portfolio deployment.

## Usage

```hcl
module "cross_account" {
  source = "./terraform/cross-account"

  enable_cross_account  = true
  enable_organizations  = true
  source_account_id     = "123456789012"
  target_account_id     = "123456789012"
  audit_account_id      = "123456789012"
  external_id           = "your-external-id"
  environment           = "production"
  parent_ou_id          = "o-exampleorgid"
}
```

## Configuration

- `enable_cross_account`: Set to true to enable cross-account roles
- `enable_organizations`: Set to true to enable AWS Organizations
- `source_account_id`: Account where requests originate
- `target_account_id`: Account where resources are deployed
- `audit_account_id`: Account for monitoring/auditing
- `external_id`: External ID for STS assume-role

## Outputs

- `portfolio_admin_group_arn`: IAM group ARN
- `cross_account_deployment_role_arn`: Deployment role ARN
- `cross_account_monitoring_role_arn`: Monitoring role ARN
- `scp_policy_arn`: Service control policy ARN
- `organizational_unit_id`: OU ID