# GitHub Amplify Security Configuration

## Overview

This document outlines security best practices for the GitHub Amplify integration, including repository secrets management, environment-specific configurations, and access control.

---

## Repository Secret Management

### Secrets to Configure

| Secret Name | Purpose | Rotation Policy |
|-------------|---------|-----------------|
| `AWS_ROLE_ARN` | IAM role ARN for GitHub Actions | Rotate if role changed |
| `AWS_AMPLIFY_APP_ID` | Amplify app identifier | Static |
| `AWS_CLOUDFRONT_DISTRIBUTION_ID` | CloudFront distribution ID | Static |
| `AWS_DEFAULT_REGION` | AWS region | Static |
| `GITHUB_TOKEN` | GitHub API access | Auto-generated |

### Creating Secrets

1. Navigate to repository **Settings** → **Secrets and variables** → **Actions**
2. Click **New repository secret**
3. Enter name and value
4. Click **Add secret**

### Secret Best Practices

- ✅ Use repository-level secrets (not organization-level) for specific deployments
- ✅ Rotate credentials quarterly or when team members change
- ✅ Never commit secrets to the repository
- ✅ Use GitHub's encrypted values feature
- ✅ Enable secret scanning for the repository

---

## Environment-Specific Configurations

### Production Environment

**Branch**: `main`  
**Stage**: `PRODUCTION`  
**Auto-build**: Enabled

**Security Controls**:
- Pull request required for merges
- At least 1 reviewer approval
- Status checks must pass
- Linear history enforced

**Environment Variables**:
```yaml
NODE_ENV: production
NPM_CONFIG_LEGACY_PEER_DEPS: true
AMPLIFY_BRANCH: main
```

### Staging Environment

**Branch**: `staging`  
**Stage**: `STAGING`  
**Auto-build**: Enabled

**Security Controls**:
- Pull request recommended (not required)
- Status checks must pass
- Linear history recommended

**Environment Variables**:
```yaml
NODE_ENV: staging
NPM_CONFIG_LEGACY_PEER_DEPS: true
AMPLIFY_BRANCH: staging
```

---

## Access Control

### IAM Role Permissions

**Amplify Deployment Role** (Least Privilege):

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "AmplifyDeploy",
      "Effect": "Allow",
      "Action": [
        "amplify:CreateDeployment",
        "amplify:GetApp",
        "amplify:GetBranch",
        "amplify:UpdateBranch"
      ],
      "Resource": [
        "arn:aws:amplify:*:*:apps/*/branches/main",
        "arn:aws:amplify:*:*:apps/*/branches/staging"
      ]
    },
    {
      "Sid": "CloudFrontInvalidate",
      "Effect": "Allow",
      "Action": [
        "cloudfront:CreateInvalidation"
      ],
      "Resource": "arn:aws:cloudfront::*:distribution/*"
    },
    {
      "Sid": "S3Deployment",
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject",
        "s3:ListBucket"
      ],
      "Resource": [
        "arn:aws:s3:::amplify-*",
        "arn:aws:s3:::amplify-*/*"
      ]
    }
  ]
}
```

### GitHub Actions Permissions

**Workflow Permissions**:

```yaml
permissions:
  contents: read
  id-token: write
  deployments: write
```

### Branch Protection

**Production Branch**:
- ✅ Require pull request
- ✅ Require approvals (minimum: 1)
- ✅ Require status checks
- ✅ Include administrators
- ✅ Require linear history
- ✅ Allow force pushes: ❌ disabled

**Staging Branch**:
- ✅ Require pull request (recommended)
- ✅ Require status checks
- ⚠️ Include administrators (optional)
- ✅ Require linear history (recommended)
- ✅ Allow force pushes: ❌ disabled

---

## OIDC Security

### Provider Configuration

**GitHub OIDC Provider**:
- **URL**: `https://token.actions.githubusercontent.com`
- **Client IDs**: `sts.amazonaws.com`
- **Thumbprint**: `A031C46782E6E6C662C2C87C76DA9D1DB1256FA0`

### Trust Policy Conditions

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

### Security Controls

- ✅ Restrict to specific repositories
- ✅ Restrict to specific branches
- ✅ Use audience validation
- ✅ Enable OIDC token expiration
- ✅ Monitor role assumptions

---

## CI/CD Security

### Workflow Security

**Secrets Protection**:
- ✅ Use GitHub secrets for AWS credentials
- ✅ Never log secrets in workflow output
- ✅ Use environment variables instead of arguments
- ✅ Enable secret scanning

**Deployment Security**:
- ✅ Verify deployment source (branch checks)
- ✅ Validate build artifacts
- ✅ Use separate roles for staging/production
- ✅ Enable deployment protection rules

**Code Security**:
- ✅ Run security scans in CI
- ✅ Audit dependencies before deployment
- ✅ Verify code ownership
- ✅ Enable branch protection

### Workflow Example

```yaml
jobs:
  deploy-production:
    if: github.ref == 'refs/heads/main'
    permissions:
      contents: read
      id-token: write
    steps:
      - name: Checkout
        uses: actions/checkout@v4
      - name: Configure AWS credentials
        uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ secrets.AWS_ROLE_ARN }}
          role-session-name: github-actions-deploy-${{ github.ref_name }}
          aws-region: us-east-1
      - name: Deploy
        run: |
          # Deployment commands
        env:
          # Sensitive data via environment variables
          AWS_SECRET_ACCESS_KEY: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
```

---

## Monitoring and Auditing

### CloudWatch Logs

**Log Groups**:
- `/aws/amplify/apps/{app-id}`
- `/aws/events`

**Log Retention**: 90 days (minimum)

### IAM Access Analyzer

**Review Points**:
- Unusual role assumptions
- Cross-account access
- Permission changes
- Failed deployments

### GitHub Security Features

**Enable**:
- ✅ Secret scanning
- ✅ Dependabot alerts
- ✅ Code scanning
- ✅ Dependency graph

---

## Compliance Considerations

### Data Protection

- ✅ Use HTTPS for all communications
- ✅ Encrypt sensitive data at rest
- ✅ Implement access logging
- ✅ Enable CloudTrail for AWS API calls

### Audit Trail

**Track**:
- Deployments (who, when, what)
- Branch merges
- Permission changes
- Secret rotations

### Regulatory Compliance

**Considerations**:
- GDPR: Data residency, right to erasure
- SOC 2: Access controls, audit trails
- PCI DSS: Payment data handling (if applicable)

---

## Incident Response

### Security Breach Response

1. **Revoke Compromised Secrets**:
   - Delete affected GitHub secrets
   - Rotate AWS credentials
   - Invalidate OIDC tokens

2. **Assess Impact**:
   - Review deployment logs
   - Check CloudWatch alerts
   - Audit recent changes

3. **Remediate**:
   - Rollback compromised deployment
   - Update security policies
   - Implement additional controls

4. **Notify**:
   - Notify stakeholders
   - Document incident
   - Update procedures

### Emergency Procedures

**Quick Revoke**:
```bash
# Revoke GitHub Actions workflows
gh repo archive

# Revoke AWS credentials
aws iam delete-access-key --user-name github-actions --access-key-id KEY_ID

# Disable OIDC provider
aws iam delete-open-id-connect-provider --open-id-connect-provider-arn ARN
```

---

## Security Checklist

### Repository Secrets
- [ ] All secrets use GitHub encrypted values
- [ ] Secrets rotate quarterly
- [ ] No secrets in repository history
- [ ] Secret scanning enabled

### IAM Configuration
- [ ] Least privilege policies applied
- [ ] OIDC provider configured correctly
- [ ] Role trust policies restricted
- [ ] Cross-account access limited

### Branch Protection
- [ ] Production branch protected
- [ ] Required reviewers configured
- [ ] Status checks enforced
- [ ] Force pushes disabled

### CI/CD Workflow
- [ ] Secrets not logged
- [ ] Branch validation implemented
- [ ] Security scans included
- [ ] Deployment protection rules enabled

### Monitoring
- [ ] CloudWatch alarms configured
- [ ] Deployment logging enabled
- [ ] Security monitoring active
- [ ] Alert channels configured

---

## Additional Security Resources

- [GitHub Security Best Practices](https://docs.github.com/en/actions/security-guides/security-hardening-for-github-actions)
- [AWS Security Best Practices](https://docs.aws.amazon.com/operator-tools/latest/userguide/security-best-practices.html)
- [OWASP CI/CD Security](https://owasp.org/www-community/CI-CD_Security_Cheat_Sheet)