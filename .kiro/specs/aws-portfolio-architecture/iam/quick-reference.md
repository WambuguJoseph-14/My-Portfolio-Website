# Quick Reference: Least-Privilege Access Controls

## Essential Files

| File | Purpose | Lines | Size |
|------|---------|-------|------|
| `iam/iam-policy-least-privilege-deployment.json` | Deployment policy with resource-specific permissions | ~120 | ~4KB |
| `iam/iam-policy-least-privilege-monitoring.json` | Read-only monitoring policy | ~90 | ~3KB |
| `iam/iam-policy-least-privilege-certificate.json` | Certificate management policy | ~60 | ~2KB |
| `iam/iam-permission-boundary.json` | Maximum permissions boundary | ~180 | ~6KB |
| `iam/s3-bucket-policy.json` | S3 bucket security policy | ~70 | ~2KB |
| `iam/scps-for-organizations.json` | Service control policies | ~150 | ~5KB |
| `terraform/iam-least-privilege.tf` | Complete Terraform setup | ~400 | ~12KB |

## Quick Commands

### AWS CLI

```bash
# Create permission boundary
aws iam create-policy \
  --policy-name permission-boundary-amplify \
  --policy-document file://iam-permission-boundary.json

# Create deployment policy
aws iam create-policy \
  --policy-name amplify-production-deployment-policy \
  --policy-document file://iam-policy-least-privilege-deployment.json

# Create monitoring policy
aws iam create-policy \
  --policy-name amplify-monitoring-policy \
  --policy-document file://iam-policy-least-privilege-monitoring.json

# Create S3 bucket
aws s3 mb s3://amplify-artifacts-${ACCOUNT_ID}

# Apply S3 bucket policy
aws s3api put-bucket-policy \
  --bucket amplify-artifacts-${ACCOUNT_ID} \
  --policy file://s3-bucket-policy.json

# Block public access
aws s3api put-public-access-block \
  --bucket amplify-artifacts-${ACCOUNT_ID} \
  --public-access-block-configuration file://s3-public-access-block.json
```

### Terraform

```bash
# Initialize
terraform init

# Plan
terraform plan \
  -var="account_id=${ACCOUNT_ID}" \
  -var="environment=production" \
  -var="app_name=portfolio" \
  -var="domain_name=josephwambugu.com"

# Apply
terraform apply \
  -var="account_id=${ACCOUNT_ID}" \
  -var="environment=production" \
  -var="app_name=portfolio" \
  -var="domain_name=josephwambugu.com"
```

## Key Variables

### Deployment Policy
- `ACCOUNT_ID`: AWS Account ID
- `AMPLIFY_APP_ID`: Amplify application ID
- `CLOUDFRONT_DISTRIBUTION_ID`: CloudFront distribution ID
- `HOSTED_ZONE_ID`: Route 53 hosted zone ID
- `ARTIFACT_BUCKET_NAME`: S3 artifact bucket name
- `ACM_CERTIFICATE_ID`: ACM certificate ID
- `SESSION_DURATION_SECONDS`: Session duration (3600-7200)

### Terraform Variables
- `environment`: production/staging/development
- `account_id`: AWS Account ID
- `region`: AWS Region (default: us-east-1)
- `app_name`: Application name
- `domain_name`: Primary domain
- `staging_domain_name`: Staging domain

## Security Checklist

- [ ] All policies use resource-specific ARNs (no wildcards)
- [ ] Session duration limits configured (1-2 hours)
- [ ] Permission boundaries applied to all roles
- [ ] MFA required for production deployments
- [ ] S3 public access blocked
- [ ] S3 encryption enabled (AES-256 or KMS)
- [ ] CloudFront OAI configured
- [ ] SCPs implemented (if applicable)
- [ ] CloudTrail enabled
- [ ] CloudWatch alarms configured

## Quick Start

1. **Update resource IDs**: Replace placeholders in JSON files with actual ARNs
2. **Create policies**: Use AWS CLI or Terraform to create policies
3. **Attach to roles**: Attach policies to IAM roles
4. **Test**: Verify permissions work correctly
5. **Monitor**: Set up CloudTrail and CloudWatch alerts

## Common Policy Statements

### Resource-Specific Permissions
```json
{
  "Resource": [
    "arn:aws:amplify:us-east-1:123456789012:apps/d1234567890abc",
    "arn:aws:amplify:us-east-1:123456789012:apps/d1234567890abc/branches/main"
  ]
}
```

### Session Duration Limits
```json
{
  "Condition": {
    "NumericLessThan": {
      "sts:DurationSeconds": 7200
    }
  }
}
```

### MFA Requirements
```json
{
  "Condition": {
    "Bool": {
      "aws:MultiFactorAuthPresent": "true"
    }
  }
}
```

## Troubleshooting

### Permission Denied
- Check CloudTrail for denied operations
- Verify resource ARNs match exactly
- Review permission boundaries

### GitHub Actions Cannot Assume Role
- Verify OIDC provider configuration
- Check repository name in trust policy
- Ensure correct branch restrictions

### S3 Access Issues
- Verify bucket policy
- Check OAI configuration
- Review encryption requirements

## Files Overview

| Category | Files |
|----------|-------|
| **IAM Policies** | 7 JSON policy files |
| **Terraform** | 5 Terraform configuration files |
| **Documentation** | 3 markdown documentation files |
| **Total** | 15 new files |

## Key Benefits

1. **Security**: Minimal permissions for all operations
2. **Compliance**: Meets security best practices
3. **Auditability**: All actions logged
4. **Reliability**: Resource-specific permissions
5. **Maintainability**: Clear documentation

## Next Steps

1. Review all policies for accuracy
2. Update resource IDs
3. Test in non-production
4. Deploy to production
5. Monitor and audit regularly