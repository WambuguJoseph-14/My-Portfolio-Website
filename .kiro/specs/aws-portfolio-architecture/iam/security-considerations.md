# IAM Security Considerations for AWS Amplify Portfolio

## Overview

This document outlines security best practices and considerations for the IAM roles and policies created for AWS Amplify portfolio deployment.

## Principle of Least Privilege

### Implementation Status

✅ **Implemented**: Each role and policy follows the principle of least privilege:

1. **AmplifyDeploymentRole**:
   - Limited to specific Amplify resources (`arn:aws:amplify:*:*:apps/*`)
   - CloudFront invalidation restricted to specific distributions
   - S3 access limited to Amplify-related buckets
   - ACM permissions limited to certificate management operations

2. **AmplifyReadOnlyRole**:
   - Read-only access to Amplify resources
   - No write or modify permissions
   - Logs access limited to Amplify log groups

3. **Resource-Level Permissions**:
   - All resources use ARN-based restrictions
   - Wildcards only where necessary (e.g., `*` for global resources)

### Permission Boundaries

Consider implementing permission boundaries for additional security:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "iam:CreateRole",
      "Resource": "arn:aws:iam::*:role/amplify-*"
    },
    {
      "Effect": "Allow",
      "Action": "iam:PutRolePolicy",
      "Resource": "arn:aws:iam::*:role/amplify-*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "iam:AttachRolePolicy",
        "iam:DetachRolePolicy"
      ],
      "Resource": "arn:aws:iam::*:role/amplify-*"
    }
  ]
}
```

## Session Duration

### Recommendations

- **AmplifyDeploymentRole**: 1 hour (3600 seconds)
  - Default for production roles
  - Reduces window for credential compromise
  
- **AmplifyReadOnlyRole**: 12 hours (43200 seconds)
  - Suitable for monitoring dashboards
  - Longer sessions reduce authentication overhead

### Configuration

```bash
# View current session duration
aws iam get-role --role-name amplify-deployment-role-production --query "Role.MaxSessionDuration"

# Update session duration (if needed)
aws iam update-role --role-name amplify-deployment-role-production --max-session-duration 3600
```

## GitHub OIDC Configuration

### Security Best Practices

1. **Repository Restrictions**:
   ```json
   {
     "Condition": {
       "StringLike": {
         "token.actions.githubusercontent.com:sub": "repo:WambuguJoseph-14/My-Portfolio-Website:*"
       }
     }
   }
   ```

2. **Branch Restrictions** (Optional):
   ```json
   {
     "Condition": {
       "StringEquals": {
         "token.actions.githubusercontent.com:sub": "repo:WambuguJoseph-14/My-Portfolio-Website:ref:refs/heads/main"
       }
     }
   }
   ```

3. **OIDC Provider Verification**:
   - Use AWS CLI to verify OIDC provider:
   ```bash
   aws iam get-open-id-connect-provider \
     --open-id-connect-provider-arn arn:aws:iam::{ACCOUNT_ID}:oidc-provider/token.actions.githubusercontent.com
   ```

### Token Lifetime

- GitHub tokens expire after 60 minutes
- Configure role session duration accordingly
- Implement automatic token refresh in CI/CD pipelines

## Access Control

### Role-Based Access Control (RBAC)

1. **Deployment Role**:
   - Assigned to GitHub Actions for automated deployments
   - Never store in code or configuration files
   - Use environment variables for role ARN

2. **Read-Only Role**:
   - Assigned to developers for monitoring
   - Never grant to automated systems
   - Use IAM groups for access management

### IAM Groups (Optional)

```bash
# Create groups
aws iam create-group --group-name amplify-deployers
aws iam create-group --group-name amplify-observers

# Add users to groups
aws iam add-user-to-group --user-name developer1 --group-name amplify-observers

# Attach policies to groups
aws iam attach-group-policy \
  --group-name amplify-observers \
  --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/amplify-read-only-policy-production
```

## Audit Logging

### CloudTrail Configuration

Enable CloudTrail for IAM and Amplify activity:

```bash
# Create CloudTrail trail
aws cloudtrail create-trail \
  --name amplify-portfolio-trail \
  --s3-bucket-name amplify-portfolio-logs \
  --is-multi-region-trail

# Enable logging for IAM and Amplify
aws cloudtrail update-trail \
  --name amplify-portfolio-trail \
  --include-global-service-events
```

### Log Retention

- CloudTrail logs: 90 days minimum
- CloudWatch logs: 30 days for operational logs
- Security logs: 1 year for compliance

### CloudWatch Alarms

```bash
# Create alarm for role assumption failures
aws cloudwatch put-metric-alarm \
  --alarm-name "AmplifyRoleAssumptionFailures" \
  --alarm-description "Alert on failed role assumptions" \
  --metric-name "EventCount" \
  --namespace "AWS/CloudTrail" \
  --statistic "Sum" \
  --period 300 \
  --threshold 1 \
  --comparison-operator "GreaterThanOrEqualToThreshold" \
  --alarm-actions arn:aws:sns:us-east-1:${ACCOUNT_ID}:security-alerts
```

## Certificate Management

### ACM Security

1. **Certificate Permissions**:
   - Only allow certificate management operations needed
   - Restrict certificate ARNs where possible
   - Enable certificate transparency logging

2. **Private Key Protection**:
   - Use ACM for certificate management
   - Never store private keys in repositories
   - Enable certificate rotation alerts

### DNS Validation Security

1. **Route 53 Permissions**:
   - Use hosted zone-specific permissions
   - Restrict to required record types
   - Enable Route 53 query logging

## Infrastructure as Code Security

### Repository Security

1. **Secrets Management**:
   - Never commit IAM credentials
   - Use GitHub Secrets for sensitive data
   - Enable secret scanning in repository

2. **Code Review**:
   - Require reviews for IAM policy changes
   - Use pull request templates
   - Enable branch protection rules

### Version Control

1. **Policy Versioning**:
   - Maintain policy version history
   - Use semantic versioning for changes
   - Document breaking changes

2. **Backups**:
   - Backup IAM policies to version control
   - Implement backup policies for IAM roles
   - Test restoration procedures

## Compliance and Standards

### PCI-DSS (if applicable)

- Encrypt data at rest and in transit
- Implement access controls
- Enable audit logging
- Regular security assessments

### SOC 2

- Maintain access control documentation
- Implement monitoring and alerting
- Regular access reviews
- Change management procedures

### HIPAA (if applicable)

- Encrypt PHI data
- Implement access controls
- Audit logging
- Business associate agreements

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

## Contact

For security concerns:
- Security Team: security@example.com
- On-Call: +1-555-0123
- Emergency: +1-555-911