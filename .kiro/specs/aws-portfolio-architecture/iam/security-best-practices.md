# CI/CD Security Best Practices for AWS Amplify Portfolio

## Overview

This document outlines security best practices for GitHub Actions CI/CD integration with AWS Amplify for Joseph Wambugu's portfolio website.

## Authentication Methods

### OIDC (Recommended) vs Access Keys

#### GitHub OIDC (Recommended)
**Advantages:**
- No long-lived credentials stored in GitHub Secrets
- Short-lived tokens (60-minute expiration)
- Automatic credential rotation
- Reduced risk of credential exposure
- AWS manages token validation

**Implementation:**
```yaml
# GitHub Actions workflow snippet
- name: Configure AWS credentials
  uses: aws-actions/configure-aws-credentials@v4
  with:
    role-to-assume: ${{ secrets.AWS_ROLE_ARN }}
    role-session-name: github-actions-deploy-${{ github.ref_name }}
    aws-region: ${{ env.AWS_REGION }}
```

#### Access Keys (Not Recommended)
**Disadvantages:**
- Long-lived credentials that must be rotated manually
- Stored in GitHub Secrets (potential exposure risk)
- No automatic expiration
- Manual rotation required every 90 days

**When to Use:**
- Legacy systems without OIDC support
- Emergency fallback scenarios
- Local development scenarios

### Token Lifetime Recommendations

| Component | Recommended Duration | Maximum Duration |
|-----------|---------------------|------------------|
| GitHub OIDC Token | 60 minutes | 60 minutes |
| AWS STS Session | 1 hour | 12 hours |
| IAM Role Session | 1 hour | 12 hours |
| Secret Rotation | 90 days | 365 days |

## Permission Boundaries

### Principle of Least Privilege

1. **Separate Environments**: Use different roles for development, staging, and production
2. **Specific Resources**: Scope permissions to specific AWS resources
3. **Action Restrictions**: Only grant necessary API actions
4. **Conditional Access**: Use conditions for branch and repository restrictions

### Permission Boundary Configuration

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DefinePermissionBoundary",
      "Effect": "Allow",
      "Action": [
        "iam:CreateRole",
        "iam:PutRolePolicy"
      ],
      "Resource": "arn:aws:iam::*:role/amplify-*",
      "Condition": {
        "StringEquals": {
          "iam:PermissionBoundary": "arn:aws:iam::{ACCOUNT_ID}:policy/permission-boundary-amplify"
        }
      }
    }
  ]
}
```

## Branch and Repository Restrictions

### GitHub OIDC Conditions

```json
{
  "Condition": {
    "StringEquals": {
      "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
    },
    "StringLike": {
      "token.actions.githubusercontent.com:sub": [
        "repo:WambuguJoseph-14/My-Portfolio-Website:ref:refs/heads/main",
        "repo:WambuguJoseph-14/My-Portfolio-Website:ref:refs/heads/staging"
      ]
    }
  }
}
```

### Environment-Specific Restrictions

1. **Production**: Only allow deployment from main branch
2. **Staging**: Allow deployment from staging branch
3. **Development**: Allow deployment from development branches

## MFA Requirements

### Production Deployment Protection

Enable MFA for production deployments:

```json
{
  "Sid": "ProductionDeploymentApproval",
  "Effect": "Deny",
  "Action": [
    "amplify:StartDeployment",
    "amplify:CreateDeployment"
  ],
  "Resource": [
    "arn:aws:amplify:*:*:apps/${AMPLIFY_APP_ID}-production/branches/main"
  ],
  "Condition": {
    "Bool": {
      "aws:MultiFactorAuthPresent": "false"
    }
  }
}
```

## Audit Trail Requirements

### CloudTrail Configuration

1. **Enable CloudTrail for all AWS regions**
2. **Log all IAM and Amplify API calls**
3. **Enable log file integrity validation**
4. **Set up log delivery to S3 bucket**

```bash
# Create CloudTrail trail
aws cloudtrail create-trail \
  --name amplify-portfolio-trail \
  --s3-bucket-name amplify-portfolio-logs \
  --is-multi-region-trail

# Enable log file integrity validation
aws cloudtrail update-trail \
  --name amplify-portfolio-trail \
  --enable-log-file-integrity
```

### Logging Requirements

1. **IAM Role Assumptions**: Log all `sts:AssumeRole` calls
2. **Deployment Activities**: Log all Amplify deployment events
3. **Access Attempts**: Log all failed authentication attempts
4. **Policy Changes**: Log all IAM policy modifications

### Log Retention

| Log Type | Retention Period |
|----------|-----------------|
| CloudTrail | 90 days |
| CloudWatch Logs | 30 days |
| Security Logs | 1 year |

## Session Management

### Role Session Duration

| Environment | Session Duration | Reason |
|-------------|-----------------|--------|
| Development | 1 hour | Quick iteration, low risk |
| Staging | 2 hours | Testing workflow, moderate risk |
| Production | 1 hour | High security, minimal exposure |

### Automatic Session Expiration

Configure session timeout in IAM roles:

```bash
# Update role session duration
aws iam update-role \
  --role-name amplify-deployment-role-production \
  --max-session-duration 3600
```

## Secrets Management

### GitHub Secrets Best Practices

1. **Use Secrets for sensitive data only**
2. **Enable secret scanning in repository**
3. **Rotate secrets regularly**
4. **Use environment-specific secrets**

### AWS Secrets Manager

1. **Store AWS credentials in Secrets Manager**
2. **Enable automatic rotation**
3. **Use KMS encryption**
4. **Configure access policies**

```bash
# Create secret in Secrets Manager
aws secretsmanager create-secret \
  --name amplify-portfolio-production-credentials \
  --description "AWS credentials for production deployment" \
  --secret-string file://credentials.json
```

## Network Security

### VPC Endpoints

Use VPC endpoints for AWS service access:

```hcl
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = var.vpc_id
  service_name      = "com.amazonaws.${var.region}.s3"
  policy            = data.aws_iam_policy_document.s3_endpoint.json
}

data "aws_iam_policy_document" "s3_endpoint" {
  statement {
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = ["arn:aws:s3:::amplify-${var.app_id}-*/*"]
  }
}
```

### Security Groups

Restrict access to necessary resources only:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "RestrictNetworkAccess",
      "Effect": "Deny",
      "Action": [
        "amplify:*",
        "s3:*"
      ],
      "Resource": "*",
      "Condition": {
        "NotIpAddress": {
          "aws:SourceIp": [
            "10.0.0.0/8",
            "172.16.0.0/12",
            "192.168.0.0/16"
          ]
        }
      }
    }
  ]
}
```

## Deployment Security

### CI/CD Pipeline Security

1. **Use OIDC authentication instead of access keys**
2. **Enable branch protection rules**
3. **Require code reviews for deployment changes**
4. **Use private repositories for deployment scripts**

### Deployment Verification

1. **Verify build artifacts before deployment**
2. **Check for malicious code in commits**
3. **Validate AWS credentials before deployment**
4. **Monitor deployment logs in real-time**

### Rollback Procedures

1. **Maintain last-known-good deployment**
2. **Enable automatic rollback on failure**
3. **Test rollback procedures regularly**

## Monitoring and Alerting

### CloudWatch Alarms

Create alarms for security events:

```bash
# Alert on failed role assumptions
aws cloudwatch put-metric-alarm \
  --alarm-name "FailedRoleAssumptions" \
  --alarm-description "Alert on failed IAM role assumptions" \
  --metric-name "EventCount" \
  --namespace "AWS/CloudTrail" \
  --statistic "Sum" \
  --period 300 \
  --threshold 1 \
  --comparison-operator "GreaterThanOrEqualToThreshold" \
  --alarm-actions arn:aws:sns:us-east-1:${ACCOUNT_ID}:security-alerts
```

### Security Notifications

1. **Real-time alerts for security events**
2. **Daily security summaries**
3. **Weekly access reviews**
4. **Monthly security audits**

## Compliance Requirements

### SOC 2

- ✅ Access control documentation
- ✅ Monitoring and alerting
- ✅ Regular access reviews
- ✅ Change management procedures

### PCI-DSS (if applicable)

- ✅ Encrypt data at rest and in transit
- ✅ Implement access controls
- ✅ Enable audit logging
- ✅ Regular security assessments

### HIPAA (if applicable)

- ✅ Encrypt PHI data
- ✅ Implement access controls
- ✅ Audit logging
- ✅ Business associate agreements

## Regular Security Reviews

### Weekly Tasks

- Review CloudTrail logs for unusual activity
- Check for unused IAM roles and policies
- Verify OIDC provider configuration

### Monthly Tasks

- Conduct access reviews
- Audit policy attachments
- Review CloudWatch alarms
- Update security configurations

### Quarterly Tasks

- Perform penetration testing
- Review and update IAM policies
- Conduct security awareness training
- Update incident response procedures

## Incident Response

### Compromised Credentials

1. **Immediate Actions**:
   - Revoke compromised credentials
   - Rotate secrets
   - Review recent activities

2. **Investigation**:
   - Review CloudTrail logs
   - Analyze access patterns
   - Identify scope of compromise

3. **Remediation**:
   - Update security configurations
   - Implement additional controls
   - Document lessons learned

### Role Compromise

1. **Isolate**:
   - Disable compromised role
   - Review attached policies
   - Assess impacted resources

2. **Investigate**:
   - Analyze CloudTrail logs
   - Review access timestamps
   - Identify affected resources

3. **Restore**:
   - Recreate role if necessary
   - Implement additional controls
   - Update monitoring configurations

## Additional Resources

- [AWS IAM Best Practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [AWS Security Best Practices](https://docs.aws.amazon.com/security/latest/developer-guide/best-practices.html)
- [GitHub Actions Security Hardening](https://docs.github.com/en/actions/security-guides/security-hardening-for-github-actions)
- [AWS Security Hub](https://aws.amazon.com/security-hub/)

## Contact

For security concerns:
- Security Team: security@example.com
- On-Call: +1-555-0123
- Emergency: +1-555-911