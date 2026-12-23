# Least-Privilege Access Controls for AWS Portfolio Architecture

## Overview

This directory contains comprehensive IAM policies, permission boundaries, and Terraform configurations for implementing least-privilege access controls for Joseph Wambugu's portfolio website deployment on AWS.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                    GITHUB ACTIONS                               │
│                  (OIDC Authentication)                          │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ AssumeRoleWithWebIdentity
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│              IAM OIDC PROVIDER                                  │
│         token.actions.githubusercontent.com                    │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ AssumeRole
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│              IAM ROLES & POLICIES                               │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  AmplifyDeploymentRole                                  │   │
│  │  • Least-Privilege Deployment Policy                    │   │
│  │  • Permission Boundary                                  │   │
│  │  • Resource-Specific Permissions                        │   │
│  └─────────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  AmplifyMonitoringRole                                  │   │
│  │  • Read-Only Monitoring Policy                          │   │
│  │  • Permission Boundary                                  │   │
│  │  • No Write Permissions                                 │   │
│  └─────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ Role Assumption
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                 AWS SERVICES                                    │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  AWS Amplify                                            │   │
│  │  • Automated builds and deployments                     │   │
│  │  • Global CDN distribution                              │   │
│  └─────────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  Amazon CloudFront                                      │   │
│  │  • Edge location caching                                │   │
│  │  • Security headers                                     │   │
│  └─────────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  Amazon S3                                              │   │
│  │  • Artifacts bucket (encrypted)                         │   │
│  │  • Public access blocked                                │   │
│  └─────────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  Amazon Route 53                                        │   │
│  │  • DNS management                                       │   │
│  │  • Health checks                                        │   │
│  └─────────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  AWS Certificate Manager                                │   │
│  │  • SSL/TLS certificates                                 │   │
│  │  • Automatic renewal                                    │   │
│  └─────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

## Files Structure

```
least-privilege-controls/
├── README.md                                              # This file
├── iam-policy-least-privilege-deployment.json            # Deployment policy
├── iam-policy-least-privilege-monitoring.json            # Monitoring policy
├── iam-policy-least-privilege-certificate.json           # Certificate policy
├── iam-permission-boundary.json                          # Permission boundary
├── s3-bucket-policy.json                                 # S3 bucket policy
├── s3-public-access-block.json                           # S3 public access block
├── scps-for-organizations.json                           # Service control policies
├── security-best-practices-least-privilege.md            # Security guide
├── terraform/
│   ├── iam-policy-least-privilege-deployment.tf          # Deployment policy (Terraform)
│   ├── iam-policy-least-privilege-monitoring.tf          # Monitoring policy (Terraform)
│   ├── iam-permission-boundary.tf                        # Permission boundary (Terraform)
│   ├── s3-bucket-policy.tf                               # S3 bucket policy (Terraform)
│   └── iam-least-privilege.tf                            # Complete setup (Terraform)
└── iam/
    ├── iam-roles-policies.json                          # CloudFormation template
    └── iam-terraform.tf                                 # Terraform configuration
```

## Security Features

### 1. Least-Privilege IAM Policies

**Deployment Policy (`iam-policy-least-privilege-deployment.json`):**
- Specific Amplify app targeting (no wildcard resources)
- Limited CloudFront invalidation to specific distribution
- S3 access restricted to specific artifact bucket
- Route 53 access limited to specific hosted zones
- Session duration limits (1-2 hours)
- MFA requirements for production deployments

**Monitoring Policy (`iam-policy-least-privilege-monitoring.json`):**
- Read-only access to CloudWatch logs
- Read-only access to Amplify configuration
- No write permissions
- No certificate management permissions

**Certificate Policy (`iam-policy-least-privilege-certificate.json`):**
- Domain-specific certificate requests
- DNS validation limited to specific hosted zones
- No wildcard permissions outside approved domains

### 2. Permission Boundaries

**Permission Boundary (`iam-permission-boundary.json`):**
- Defines maximum permissions that can be granted
- Prevents privilege escalation
- Requires MFA for critical operations
- Denies high-risk IAM actions

### 3. S3 Security

**S3 Bucket Policy (`s3-bucket-policy.json`):**
- Block public access entirely
- Require encryption for all uploads
- Require MFA for deletions
- Allow only specific roles to access

**S3 Public Access Block (`s3-public-access-block.json`):**
- Block all public access
- Block public policies
- Ignore public ACLs
- Restrict public buckets

### 4. Service Control Policies (SCPs)

**Service Control Policies (`scps-for-organizations.json`):**
- Deny public S3 bucket access
- Require MFA for production operations
- Require encryption for S3 and EBS
- Deny region outside allowed list

## Quick Start

### Using Terraform (Recommended)

```bash
# Initialize Terraform
cd terraform
terraform init

# Plan the deployment
terraform plan \
  -var "account_id=${AWS_ACCOUNT_ID}" \
  -var "environment=production" \
  -var "app_name=portfolio" \
  -var "domain_name=josephwambugu.com" \
  -var "staging_domain_name=staging.josephwambugu.com"

# Apply the configuration
terraform apply \
  -var "account_id=${AWS_ACCOUNT_ID}" \
  -var "environment=production" \
  -var "app_name=portfolio" \
  -var "domain_name=josephwambugu.com" \
  -var "staging_domain_name=staging.josephwambugu.com"
```

### Using IAM Policies

**Deploy Permission Boundary:**
```bash
aws iam create-policy \
  --policy-name permission-boundary-amplify \
  --policy-document file://iam-permission-boundary.json
```

**Deploy Deployment Policy:**
```bash
aws iam create-policy \
  --policy-name amplify-production-deployment-policy \
  --policy-document file://iam-policy-least-privilege-deployment.json
```

**Deploy Monitoring Policy:**
```bash
aws iam create-policy \
  --policy-name amplify-monitoring-policy \
  --policy-document file://iam-policy-least-privilege-monitoring.json
```

**Deploy Certificate Policy:**
```bash
aws iam create-policy \
  --policy-name amplify-certificate-policy \
  --policy-document file://iam-policy-least-privilege-certificate.json
```

**Deploy S3 Bucket Policy:**
```bash
aws s3api put-bucket-policy \
  --bucket amplify-artifacts-bucket \
  --policy file://s3-bucket-policy.json
```

## Configuration Variables

### Deployment Policy Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `account_id` | AWS Account ID | `123456789012` |
| `amplify_app_id` | Amplify App ID | `d1234567890abc` |
| `branch_name` | Deployment branch | `main` |
| `cloudfront_distribution_id` | CloudFront Distribution ID | `E1234567890ABC` |
| `hosted_zone_id` | Route 53 Hosted Zone ID | `/hostedzone/Z1234567890ABC` |
| `artifact_bucket_name` | S3 artifact bucket name | `amplify-portfolio-prod-123456789012` |
| `acm_certificate_id` | ACM Certificate ID | `arn:aws:acm:us-east-1:123456789012:certificate/12345678-1234-1234-1234-123456789012` |
| `session_duration` | Session duration in seconds | `3600` |

### Terraform Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `environment` | Deployment environment | `production` |
| `account_id` | AWS Account ID | N/A |
| `region` | AWS Region | `us-east-1` |
| `app_name` | Application name | `portfolio` |
| `domain_name` | Primary domain | `josephwambugu.com` |
| `staging_domain_name` | Staging domain | `staging.josephwambugu.com` |

## Security Checklist

### IAM Security
- [ ] Permission boundaries applied to all roles
- [ ] Session duration limits configured
- [ ] MFA required for production deployments
- [ ] Resource-specific permissions (no wildcards)
- [ ] Read-only monitoring role configured

### S3 Security
- [ ] Public access blocked
- [ ] Encryption enabled
- [ ] Versioning enabled
- [ ] Access logging configured
- [ ] MFA delete enabled

### CloudFront Security
- [ ] Security headers configured
- [ ] Origin access identity configured
- [ ] Field-level encryption enabled (if needed)
- [ ] WAF Web ACL attached

### Certificate Security
- [ ] DNS validation used
- [ ] Certificate transparency logging enabled
- [ ] Automatic renewal configured
- [ ] Domain restrictions enforced

## Monitoring and Alerts

### CloudWatch Alarms

Create alarms for:
- Failed role assumptions
- Certificate expiration
- S3 access patterns
- Deployment failures

### CloudTrail Integration

Enable CloudTrail for:
- All IAM operations
- Amplify operations
- CloudFront operations
- Route 53 operations

## Best Practices

### 1. Regular Reviews
- Review IAM policies quarterly
- Audit access logs weekly
- Test permission boundaries regularly

### 2. Monitoring
- Set up alerts for suspicious activity
- Monitor role assumptions
- Track certificate expirations

### 3. Rotation
- Rotate credentials regularly
- Update certificates before expiration
- Review and update policies periodically

## Troubleshooting

### Common Issues

1. **Role creation fails**
   - Verify permission boundary exists
   - Check AWS service limits
   - Review CloudTrail logs

2. **Permission denied errors**
   - Verify attached policies
   - Check resource ARNs
   - Review permission boundaries

3. **GitHub Actions cannot assume role**
   - Verify OIDC provider configuration
   - Check repository name in trust policy
   - Ensure correct branch restrictions

## Additional Resources

- [AWS IAM Best Practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [AWS Security Best Practices](https://docs.aws.amazon.com/security/latest/developer-guide/best-practices.html)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
- [AWS IAM Access Analyzer](https://aws.amazon.com/iam/access-analyzer/)

## Support

For issues:
- Check documentation in this directory
- Review AWS documentation links
- Contact infrastructure team

## License

This configuration is provided as-is for Joseph Wambugu's portfolio website deployment.