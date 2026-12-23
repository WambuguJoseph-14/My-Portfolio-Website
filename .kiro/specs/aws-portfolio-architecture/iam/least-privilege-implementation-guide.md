# Least-Privilege Access Controls Implementation Guide

## Overview

This guide provides step-by-step instructions for implementing least-privilege access controls for AWS Amplify portfolio deployment.

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform installed (if using Terraform)
- GitHub repository for OIDC integration
- AWS Account with appropriate permissions

## Implementation Steps

### Step 1: Review Current IAM Configuration

```bash
# List existing IAM policies
aws iam list-policies --scope Local

# List existing IAM roles
aws iam list-roles

# Check CloudTrail status
aws cloudtrail describe-trails
```

### Step 2: Create Permission Boundary

```bash
# Create permission boundary policy
aws iam create-policy \
  --policy-name permission-boundary-amplify \
  --policy-document file://iam-permission-boundary.json

# Get policy ARN
aws iam list-policies --policy-name-permission-boundary-amplify
```

**Terraform Alternative:**
```bash
cd terraform
terraform apply -var="account_id=${ACCOUNT_ID}" -var="environment=production"
```

### Step 3: Create Deployment Policy

```bash
# Update placeholders in policy file
sed -i "s/{ACCOUNT_ID}/${ACCOUNT_ID}/g" iam-policy-least-privilege-deployment.json
sed -i "s/{AMPLIFY_APP_ID}/${AMPLIFY_APP_ID}/g" iam-policy-least-privilege-deployment.json
sed -i "s/{CLOUDFRONT_DISTRIBUTION_ID}/${CLOUDFRONT_DISTRIBUTION_ID}/g" iam-policy-least-privilege-deployment.json
sed -i "s/{HOSTED_ZONE_ID}/${HOSTED_ZONE_ID}/g" iam-policy-least-privilege-deployment.json
sed -i "s/{SESSION_DURATION_SECONDS}/${SESSION_DURATION_SECONDS}/g" iam-policy-least-privilege-deployment.json

# Create deployment policy
aws iam create-policy \
  --policy-name amplify-production-deployment-policy \
  --policy-document file://iam-policy-least-privilege-deployment.json
```

### Step 4: Create Monitoring Policy

```bash
# Update placeholders
sed -i "s/{ACCOUNT_ID}/${ACCOUNT_ID}/g" iam-policy-least-privilege-monitoring.json
sed -i "s/{AMPLIFY_APP_ID}/${AMPLIFY_APP_ID}/g" iam-policy-least-privilege-monitoring.json

# Create monitoring policy
aws iam create-policy \
  --policy-name amplify-monitoring-policy \
  --policy-document file://iam-policy-least-privilege-monitoring.json
```

### Step 5: Create Certificate Policy

```bash
# Update placeholders
sed -i "s/{ACCOUNT_ID}/${ACCOUNT_ID}/g" iam-policy-least-privilege-certificate.json
sed -i "s/{HOSTED_ZONE_ID}/${HOSTED_ZONE_ID}/g" iam-policy-least-privilege-certificate.json

# Create certificate policy
aws iam create-policy \
  --policy-name amplify-certificate-policy \
  --policy-document file://iam-policy-least-privilege-certificate.json
```

### Step 6: Create S3 Bucket Policy

```bash
# Create S3 bucket
aws s3 mb s3://amplify-artifacts-${ACCOUNT_ID}

# Update placeholders
sed -i "s/{BUCKET_NAME}/amplify-artifacts-${ACCOUNT_ID}/g" s3-bucket-policy.json

# Apply S3 bucket policy
aws s3api put-bucket-policy \
  --bucket amplify-artifacts-${ACCOUNT_ID} \
  --policy file://s3-bucket-policy.json

# Enable S3 encryption
aws s3api put-bucket-encryption \
  --bucket amplify-artifacts-${ACCOUNT_ID} \
  --server-side-encryption-configuration file://s3-encryption-config.json

# Block public access
aws s3api put-public-access-block \
  --bucket amplify-artifacts-${ACCOUNT_ID} \
  --public-access-block-configuration file://s3-public-access-block.json
```

### Step 7: Configure Service Control Policies (Optional)

```bash
# Create SCP
aws organizations create-policy \
  --name amplify-security-controls \
  --type SERVICE_CONTROL_POLICY \
  --description "Security controls for Amplify deployment" \
  --content file://scps-for-organizations.json
```

### Step 8: Create IAM Roles

```bash
# Create deployment role
aws iam create-role \
  --role-name amplify-production-deployment-role \
  --assume-role-policy-document file://amplify-deployment-trust-policy.json

# Attach permission boundary
aws iam put-role-permissions-boundary \
  --role-name amplify-production-deployment-role \
  --permissions-boundary arn:aws:iam::${ACCOUNT_ID}:policy/permission-boundary-amplify

# Attach deployment policy
aws iam attach-role-policy \
  --role-name amplify-production-deployment-role \
  --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/amplify-production-deployment-policy

# Create monitoring role
aws iam create-role \
  --role-name amplify-monitoring-role \
  --assume-role-policy-document file://amplify-read-only-trust-policy.json

# Attach permission boundary
aws iam put-role-permissions-boundary \
  --role-name amplify-monitoring-role \
  --permissions-boundary arn:aws:iam::${ACCOUNT_ID}:policy/permission-boundary-amplify

# Attach monitoring policy
aws iam attach-role-policy \
  --role-name amplify-monitoring-role \
  --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/amplify-monitoring-policy
```

## Terraform Implementation

### Option 1: Individual Resources

```bash
# Deploy permission boundary
cd terraform
terraform apply \
  -var="account_id=${ACCOUNT_ID}" \
  -var="environment=production" \
  -target=aws_iam_policy.permission_boundary

# Deploy deployment policy
terraform apply \
  -var="account_id=${ACCOUNT_ID}" \
  -var="environment=production" \
  -target=aws_iam_policy.deployment_policy

# Deploy monitoring policy
terraform apply \
  -var="account_id=${ACCOUNT_ID}" \
  -var="environment=production" \
  -target=aws_iam_policy.monitoring_policy

# Deploy S3 bucket
terraform apply \
  -var="account_id=${ACCOUNT_ID}" \
  -var="environment=production" \
  -target=aws_s3_bucket.artifacts
```

### Option 2: Complete Setup

```bash
# Deploy all resources
terraform apply \
  -var="account_id=${ACCOUNT_ID}" \
  -var="environment=production" \
  -var="app_name=portfolio" \
  -var="domain_name=josephwambugu.com"
```

## Verification

### Verify IAM Policies

```bash
# List policies
aws iam list-policies --policy-name-prefix amplify

# Get policy details
aws iam get-policy --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/amplify-production-deployment-policy

# Check policy version
aws iam get-policy-version \
  --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/amplify-production-deployment-policy \
  --version-id v1
```

### Verify IAM Roles

```bash
# List roles
aws iam list-roles --role-name-prefix amplify

# Get role details
aws iam get-role --role-name amplify-production-deployment-role

# Check attached policies
aws iam list-attached-role-policies --role-name amplify-production-deployment-role
```

### Verify S3 Bucket

```bash
# List buckets
aws s3 ls

# Check bucket policy
aws s3api get-bucket-policy --bucket amplify-artifacts-${ACCOUNT_ID}

# Check encryption
aws s3api get-bucket-encryption --bucket amplify-artifacts-${ACCOUNT_ID}

# Check public access block
aws s3api get-public-access-block --bucket amplify-artifacts-${ACCOUNT_ID}
```

### Verify CloudFormation/CloudTrail

```bash
# Check CloudTrail
aws cloudtrail describe-trails

# Check CloudWatch logs
aws logs describe-log-groups --log-group-name-prefix /aws/amplify
```

## Testing

### Test Deployment Role

```bash
# Test assume role
aws sts assume-role \
  --role-arn arn:aws:iam::${ACCOUNT_ID}:role/amplify-production-deployment-role \
  --role-session-name test-deployment

# Test deployment
aws amplify create-deployment \
  --app-id ${AMPLIFY_APP_ID} \
  --branch-name main
```

### Test Monitoring Role

```bash
# Test assume role
aws sts assume-role \
  --role-arn arn:aws:iam::${ACCOUNT_ID}:role/amplify-monitoring-role \
  --role-session-name test-monitoring

# Test read operations
aws amplify list-apps
aws amplify list-branches --app-id ${AMPLIFY_APP_ID}
```

### Test S3 Access

```bash
# Test S3 access
aws s3 ls s3://amplify-artifacts-${ACCOUNT_ID}
aws s3 cp test-file.txt s3://amplify-artifacts-${ACCOUNT_ID}/
```

## Troubleshooting

### Common Issues

**1. Permission Denied Errors**

```bash
# Check CloudTrail for denied operations
aws cloudtrail lookup-events \
  --lookup-attributes AttributeKey=EventName,AttributeValue=CreateRole

# Check policy evaluation
aws iam simulate-custom-policy \
  --policy-inputs file://iam-policy-least-privilege-deployment.json \
  --action-names amplify:CreateApp
```

**2. GitHub Actions Cannot Assume Role**

```bash
# Verify OIDC configuration
aws iam list-open-id-connect-providers

# Check trust policy
aws iam get-role --role-name amplify-production-deployment-role
```

**3. Resource Not Found**

```bash
# Verify resource existence
aws amplify get-app --app-id ${AMPLIFY_APP_ID}
aws s3 ls s3://amplify-artifacts-${ACCOUNT_ID}
```

### Log Locations

- CloudTrail: `/aws/cloudtrail`
- Amplify: `/aws/amplify/{APP_ID}`
- CloudFront: `/aws/cloudfront/{DISTRIBUTION_ID}`

## Maintenance

### Regular Reviews

**Weekly:**
- Review CloudTrail logs
- Check for unused IAM roles
- Verify permission boundary compliance

**Monthly:**
- Conduct access reviews
- Audit policy attachments
- Review CloudWatch alarms

**Quarterly:**
- Review and update IAM policies
- Perform penetration testing
- Update incident response procedures

### Rotation

- Rotate credentials every 90 days
- Update certificates 30 days before expiration
- Review and update policies quarterly

## Security Checklist

- [ ] Permission boundaries applied to all roles
- [ ] Session duration limits configured
- [ ] MFA required for production deployments
- [ ] Resource-specific permissions (no wildcards)
- [ ] Read-only monitoring role configured
- [ ] S3 public access blocked
- [ ] S3 encryption enabled
- [ ] CloudFront OAI configured
- [ ] SCPs implemented (if applicable)
- [ ] CloudTrail enabled
- [ ] CloudWatch alarms configured
- [ ] Access logging enabled
- [ ] Certificate transparency logging enabled
- [ ] Regular security reviews scheduled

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