# AWS Portfolio Deployment - Security Documentation

## Security Best Practices for Single-Account Architecture

This document covers security best practices for deploying Joseph Wambugu's portfolio website on AWS.

## 1. IAM Security

### 1.1 Principle of Least Privilege

All IAM policies are designed following the principle of least privilege:

- **Portfolio Administrators Group**: Has AdministratorAccess to manage the portfolio website
- **Amplify Deployment Role**: Limited to Amplify, S3, CloudFront, ACM, Route 53, and CloudWatch
- **CI/CD Role**: Limited to deployment operations only

### 1.2 IAM Role Best Practices

**Role Naming Convention:**
- Use descriptive names: `amplify-deployment-role`, `ci-cd-role`
- Include environment: `amplify-deployment-role-production`
- Use paths for organization: `/portfolio/amplify-deployment-role`

**Session Duration Recommendations:**
- Short-lived sessions: 1 hour (3600 seconds)
- Maximum session duration: 12 hours (43200 seconds)
- For CI/CD: Use 1 hour sessions with automatic renewal

### 1.3 MFA Requirements

**MFA for Portfolio Administrators:**
```bash
# Enable MFA for a user
aws iam enable-mfa-device \
  --user-name joseph-admin \
  --serial-number arn:aws:iam::{ACCOUNT_ID}:mfa/joseph-admin \
  --authentication-codes 123456 654321

# Require MFA for sensitive operations
aws iam create-virtual-mfa-device \
  --virtual-mfa-device-name joseph-admin-mfa \
  --qr-code-png file://qrcode.png
```

**MFA-protected IAM Policy:**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Deny",
      "Action": [
        "iam:*",
        "organizations:*",
        "account:*"
      ],
      "Resource": "*",
      "Condition": {
        "Bool": {
          "aws:MultiFactorAuthPresent": "false"
        }
      }
    }
  ]
}
```

## 2. Cross-Account Access Security

### 2.1 When Cross-Account Access Is Needed

Cross-account access is **NOT recommended** for this portfolio website because:
1. Simple single-tenant architecture
2. No compliance requirements mandating account separation
3. Minimal operational overhead with single account

**If cross-account access becomes necessary:**
- Use external IDs for STS assume-role
- Implement MFA for cross-account role assumption
- Use temporary credentials only
- Implement session timeout policies

### 2.2 Cross-Account Security Checklist

- [ ] Use external IDs for all cross-account trust relationships
- [ ] Enable MFA for cross-account role assumption
- [ ] Implement session duration limits (max 1 hour)
- [ ] Audit cross-account access with CloudTrail
- [ ] Use IAM Access Analyzer for privilege monitoring
- [ ] Implement resource-based policies where possible

## 3. ACM Certificate Security

### 3.1 Certificate Management

**Certificate Best Practices:**
- Use ACM for certificate management (automated renewal)
- Enable certificate transparency logging
- Rotate certificates before expiration (recommended: 30 days prior)
- Use private CAs for internal services (if needed)

**ACM Best Practices:**
```bash
# Request certificate with transparency logging
aws acm request-certificate \
  --domain-name josephwambugu.com \
  --validation-method DNS \
  --options CertificateTransparencyLoggingPreference=ENABLED

# Configure certificate rotation
aws acm add-tags-to-certificate \
  --certificate-arn arn:aws:acm:us-east-1:{ACCOUNT_ID}:certificate/xxx \
  --tags Key=RotationPolicy,Value=30-days-before-expiry
```

### 3.2 Certificate Security Controls

**Certificate Access Policy:**
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "acm:DescribeCertificate",
        "acm:GetCertificate"
      ],
      "Resource": "*",
      "Condition": {
        "StringEquals": {
          "aws:PrincipalTag/Department": "Engineering"
        }
      }
    }
  ]
}
```

## 4. CloudFront Security

### 4.1 Security Headers

**Recommended CloudFront Response Headers Policy:**
```json
{
  "HeadersSecurityConfig": {
    "SecurityHeadersConfig": {
      "ContentTypeOptions": {
        "Override": true,
        "Status": "ENABLED"
      },
      "FrameOptions": {
        "Override": true,
        "Status": "ENABLED",
        "FrameOption": "DENY"
      },
      "ReferrerPolicy": {
        "Override": true,
        "Status": "ENABLED",
        "ReferrerPolicy": "strict-origin-when-cross-origin"
      },
      "StrictTransportSecurity": {
        "Override": true,
        "Status": "ENABLED",
        "AccessControlMaxAgeSec": 63072000,
        "IncludeSubdomains": true,
        "Preload": true
      },
      "XSSProtection": {
        "Override": true,
        "Status": "ENABLED",
        "ModeBlock": true,
        "Protection": true
      }
    }
  }
}
```

### 4.2 Field-Level Encryption (Optional)

For portfolios with contact forms that collect sensitive data:
```bash
# Enable field-level encryption
aws cloudfront update-distribution \
  --id <DISTRIBUTION_ID> \
  --distribution-config file://distribution-config.json
```

## 5. WAF Security

### 5.1 Web ACL Configuration

**Recommended WAF Rules:**
- SQL injection protection
- XSS protection
- Bot control
- Rate-based rules
-_geo restriction_ for known malicious regions

```bash
# Create WAF Web ACL
aws waf-regional create-web-acl \
  --name portfolio-web-acl \
  --metric-name PortfolioWebACL \
  --default-action Allow={
    Type=ALLOW
  }

# Add SQL injection rule
aws waf-regional create-rule \
  --name sql-injection-rule \
  --metric-name SQLInjectionRule \
  --predicates Type=SQLInjectionMatch,DataId=sql-injection-match-id,Negated=False
```

### 5.2 Shield Standard

**AWS Shield Standard is automatically enabled** for all AWS accounts. Verify configuration:

```bash
# Check Shield protection status
aws shield describe-subscription

# Enable additional Shield features
aws shield enable-advanced-scaling
```

## 6. Logging and Monitoring

### 6.1 CloudTrail Configuration

**Enable CloudTrail for all regions:**
```bash
# Create CloudTrail trail
aws cloudtrail create-trail \
  --name portfolio-cloudtrail \
  --s3-bucket-name portfolio-cloudtrail-logs-{ACCOUNT_ID} \
  --is-multi-region-trail \
  --include-global-service-events

# Enable CloudTrail encryption
aws cloudtrail update-trail \
  --name portfolio-cloudtrail \
  --kms-key-id alias/cloudtrail-encryption
```

**CloudTrail Logging for IAM:**
- All IAM API calls
- STS assume-role calls
- Cross-account access attempts

### 6.2 CloudWatch Logs

**Log Groups to Monitor:**
- `/aws/amplify/apps/<app-id>` - Amplify deployment logs
- `/aws/cloudfront/<distribution-id>` - CloudFront access logs
- `/aws/route53/<hosted-zone-id>` - Route 53 query logs

**Log Retention Policy:**
- Security logs: 365 days
- Application logs: 90 days
- Access logs: 30 days

```bash
# Set log retention
aws logs put-retention-policy \
  --log-group-name /aws/amplify/apps/<app-id> \
  --retention-in-days 90
```

### 6.3 Access Logging

**Enable access logging for S3:**
```bash
# Enable access logging for Amplify bucket
aws s3api put-bucket-versioning \
  --bucket amplify-bucket-name \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-policy \
  --bucket amplify-bucket-name \
  --policy file://access-logging-policy.json
```

## 7. Audit Logging

### 7.1 Audit Requirements

**Critical Events to Audit:**
- IAM role assumption
- Certificate creation/ modification
- DNS record changes
- Amplify deployment failures
- CloudFront cache invalidation
- S3 bucket policy changes

### 7.2 Audit Query Examples

**IAM Role Assumptions:**
```bash
# Find all role assumptions
aws cloudtrail lookup-events \
  --lookup-attributes AttributeKey=EventName,AttributeValue=AssumeRole \
  --start-time $(date -d '7 days ago' +%Y-%m-%d) \
  --end-time $(date +%Y-%m-%d)
```

**Certificate Changes:**
```bash
# Find certificate changes
aws cloudtrail lookup-events \
  --lookup-attributes AttributeKey=ResourceName,AttributeValue=ACM \
  --start-time $(date -d '30 days ago' +%Y-%m-%d)
```

## 8. Security Compliance

### 8.1 AWS Compliance Programs

The portfolio deployment should align with:
- **SOC 2**: Access controls and monitoring
- **PCI DSS**: If collecting payment information
- **HIPAA**: If handling health information (not applicable for portfolio)

### 8.2 IAM Access Analyzer

**Enable IAM Access Analyzer:**
```bash
# Enable Access Analyzer
aws access-analyzer create-analyzer \
  --analyzer-name portfolio-analyzer \
  --type ACCOUNT

# List findings
aws access-analyzer list-findings \
  --analyzer-arn arn:aws:access-analyzer:us-east-1:{ACCOUNT_ID}:analyzer/portfolio-analyzer
```

### 8.3 Security Hub

**Enable AWS Security Hub:**
```bash
# Enable Security Hub
aws securityhub enable-security-administrator \
  --admin-account-id {ADMIN_ACCOUNT_ID}

# Enablestandards
aws securityhub enable-security-administrator \
  --auto-enable-standards ARN
```

## 9. Incident Response

### 9.1 Compromised Credentials

**Steps to take:**
1. Immediately rotate access keys
2. Revoke active sessions
3. Review CloudTrail logs for unauthorized activity
4. Enable MFA if not already enabled
5. Update IAM policies if needed

```bash
# List active sessions
aws sts list-credentials-for-identity

# Revoke sessions
aws sts revoke-session \
  --session-arn arn:aws:sts::{ACCOUNT_ID}:federated-user/session-name
```

### 9.2 Data Breach Response

**Immediate actions:**
1. Isolate affected resources
2. Review CloudTrail and CloudWatch logs
3. Notify AWS Security if necessary
4. Follow incident response playbook

## 10. Security Checklist

**Pre-Deployment Security Checklist:**
- [ ] IAM roles created with least privilege
- [ ] MFA enabled for all admin users
- [ ] CloudTrail enabled and logging
- [ ] CloudWatch alarms configured
- [ ] ACM certificates using DNS validation
- [ ] CloudFront security headers configured
- [ ] WAF Web ACL deployed
- [ ] Access logging enabled for S3
- [ ] IAM Access Analyzer enabled
- [ ] Security Hub enabled
- [ ] Audit policies configured
- [ ] Incident response plan documented

**Post-Deployment Security Checklist:**
- [ ] All secrets removed from code
- [ ] IAM policies reviewed for over-permissioning
- [ ] Access logs verified
- [ ] Security alerts tested
- [ ] Backup procedures documented
- [ ] Disaster recovery procedures documented