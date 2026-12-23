# GitHub Amplify Deployment Runbook

## Overview

This runbook provides step-by-step instructions for connecting the GitHub repository to AWS Amplify for continuous deployment.

---

## Quick Start

### Prerequisites

- AWS CLI configured with appropriate permissions
- GitHub repository: `WambuguJoseph-14/My-Portfolio-Website`
- Terraform installed (optional, for IaC approach)

### Method Summary

| Method | Time | Complexity | Recommended |
|--------|------|------------|-------------|
| Terraform | 15 min | Low | ✅ Yes |
| AWS Console | 20 min | Medium | Yes |
| AWS CLI | 25 min | High | For automation |

---

## Method 1: Terraform (Automated)

### Step 1: Navigate to Terraform Directory

```bash
cd "e:\Projects\websites\Opencode-antigravity-Websites-project\Joseph wambugu portfolio\.kiro\specs\aws-portfolio-architecture\terraform"
```

### Step 2: Initialize Terraform

```bash
terraform init -reconfigure
```

### Step 3: Configure Variables

Create a `terraform.tfvars` file:

```hcl
github_owner = "WambuguJoseph-14"
github_repo  = "My-Portfolio-Website"
environment  = "production"
enable_github_oidc = true
enable_amplify_app   = true
enable_webhook       = true
```

### Step 4: Preview Changes

```bash
terraform plan
```

### Step 5: Apply Configuration

```bash
terraform apply
```

Confirm with `yes` when prompted.

### Step 6: Retrieve Outputs

```bash
# Get Amplify app ID
terraform output primary_amplify_app_id

# Get default domain
terraform output primary_amplify_default_domain

# Get OIDC provider ARN
terraform output github_oidc_provider_arn
```

---

## Method 2: AWS Console (Manual)

### Step 1: Create Amplify App

1. Navigate to [AWS Amplify Console](https://console.aws.amazon.com/amplify/)
2. Click **Get started** under "Deploy"
3. Select **Host frontend**
4. Choose **GitHub**
5. Click **Connect branches**

### Step 2: Connect GitHub Repository

1. Authorize AWS to access your GitHub account
2. Find repository: **WambuguJoseph-14/My-Portfolio-Website**
3. Click **Connect**
4. Select branches:
   - `main` → Production
   - `staging` → Staging

### Step 3: Configure Build Settings

**Production Branch (main):**
```
Branch name: main
IAM service role: Create new role
Auto-build: Enabled
Environment variables:
  - NODE_ENV: production
```

**Staging Branch (staging):**
```
Branch name: staging
IAM service role: Create new role
Auto-build: Enabled
Environment variables:
  - NODE_ENV: staging
```

### Step 4: Review and Deploy

1. Click **Save and deploy**
2. Wait for initial build (3-5 minutes)
3. Verify deployment status

### Step 5: Configure Webhook

1. Go to Amplify app **Settings** → **Domain management**
2. Note the Amplify domain
3. Configure GitHub webhook:
   - URL: `https://amplify.amazonaws.com/webhook`
   - Secret: Generate secure secret
   - Events: Push events

---

## Method 3: AWS CLI (Scripted)

### Step 1: Create OIDC Provider

```bash
# Create GitHub OIDC provider
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com \
  --thumbprint-list A031C46782E6E6C662C2C87C76DA9D1DB1256FA0
```

### Step 2: Create IAM Role

```bash
# Create trust policy
cat > amplify-trust-policy.json << EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::{ACCOUNT_ID}:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:WambuguJoseph-14/My-Portfolio-Website:*"
        }
      }
    }
  ]
}
EOF

# Create IAM role
aws iam create-role \
  --role-name amplify-deployment-role \
  --assume-role-policy-document file://amplify-trust-policy.json \
  --path /portfolio/
```

### Step 3: Attach Policies

```bash
# Attach Amplify policy
aws iam attach-role-policy \
  --role-name amplify-deployment-role \
  --policy-arn arn:aws:iam::aws:policy/AmplifyFullAccess

# Create and attach custom policy
aws iam put-role-policy \
  --role-name amplify-deployment-role \
  --policy-name amplify-deployment-policy \
  --policy-document file://amplify-policy.json
```

### Step 4: Create Amplify App

```bash
# Create Amplify app
aws amplify create-app \
  --name joseph-portfolio \
  --repository https://github.com/WambuguJoseph-14/My-Portfolio-Website \
  --platform WEB \
  --description "Joseph Wambugu Portfolio Website" \
  --environment-variables NODE_ENV=production \
  --enable-auto-build
```

### Step 5: Create Branches

```bash
# Get app ID
APP_ID=$(aws amplify list-apps --query 'apps[?name==`joseph-portfolio`].appId' --output text)

# Create production branch
aws amplify create-branch \
  --app-id $APP_ID \
  --branch-name main \
  --stage PRODUCTION \
  --enable-auto-build \
  --environment-variables NODE_ENV=production

# Create staging branch
aws amplify create-branch \
  --app-id $APP_ID \
  --branch-name staging \
  --stage STAGING \
  --enable-auto-build \
  --environment-variables NODE_ENV=staging
```

### Step 6: Configure Webhook

```bash
# Create CodeBuild webhook
aws codebuild create-webhook \
  --project-name $APP_ID \
  --filter-groups '[[{"type":"EVENT","pattern":"PUSH"}]]'
```

---

## GitHub Actions Workflow Setup

### Step 1: Create Workflow Directory

```bash
mkdir -p .github/workflows
```

### Step 2: Create Workflow File

Create `.github/workflows/aws-amplify-deploy.yml` with the content from `iam/github-actions-workflow.yml`

### Step 3: Configure GitHub Secrets

Navigate to repository **Settings** → **Secrets and variables** → **Actions** and add:

| Secret Name | Value |
|-------------|-------|
| `AWS_ROLE_ARN` | ARN of the deployment role |
| `AWS_AMPLIFY_APP_ID` | Amplify app ID |
| `AWS_CLOUDFRONT_DISTRIBUTION_ID` | CloudFront distribution ID |
| `AWS_DEFAULT_REGION` | us-east-1 |

### Step 4: Enable Branch Protection

Navigate to repository **Settings** → **Branches** and add rules:

**For `main` branch:**
- Require pull request
- Require approvals (1 minimum)
- Require status checks
- Include administrators

**For `staging` branch:**
- Require pull request (recommended)
- Require status checks

---

## Verification Steps

### Verify OIDC Provider

```bash
aws iam get-open-id-connect-provider \
  --open-id-connect-provider-arn arn:aws:iam::{ACCOUNT_ID}:oidc-provider/token.actions.githubusercontent.com
```

### Verify Amplify App

```bash
aws amplify get-app \
  --app-id $APP_ID
```

### Verify Branch Configuration

```bash
aws amplify get-branch \
  --app-id $APP_ID \
  --branch-name main

aws amplify get-branch \
  --app-id $APP_ID \
  --branch-name staging
```

### Verify Webhook

```bash
# List webhooks
aws codebuild list-webhooks

# Test webhook
aws codebuild batch-get-webhooks
```

### Test Deployment

1. Push to `staging` branch
2. Monitor GitHub Actions workflow
3. Verify deployment in Amplify console
4. Test staging URL

---

## Troubleshooting

### OIDC Provider Issues

**Error**: "Invalid provider ARN"

**Solution**:
```bash
# Verify provider exists
aws iam list-open-id-connect-providers

# Recreate if needed
aws iam delete-open-id-connect-provider \
  --open-id-connect-provider-arn $OIDC_ARN

aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com \
  --thumbprint-list A031C46782E6E6C662C2C87C76DA9D1DB1256FA0
```

### Amplify Deployment Issues

**Error**: "Access Denied"

**Solution**:
```bash
# Verify IAM role permissions
aws iam list-attached-role-policies \
  --role-name amplify-deployment-role

# Check trust policy
aws iam get-role \
  --role-name amplify-deployment-role \
  --query 'Role.AssumeRolePolicyDocument'
```

### Webhook Issues

**Error**: "Webhook not triggering"

**Solution**:
```bash
# Test webhook manually
gh repo webhook test <webhook-id>

# Verify webhook configuration
gh repo webhook list
```

---

## Post-Deployment Steps

### 1. Configure Custom Domain (Optional)

```bash
aws amplify create-domain-association \
  --app-id $APP_ID \
  --domain-name josephwambugu.com \
  --enable-auto-sub-domain
```

### 2. Set Up Monitoring

```bash
# Create CloudWatch alarms
aws cloudwatch put-metric-alarm \
  --alarm-name AmplifyDeploymentFailures \
  --alarm-description "Alert on Amplify deployment failures" \
  --metric-name DeploymentFailure \
  --namespace AWS/Amplify \
  --statistic Sum \
  --period 300 \
  --threshold 1 \
  --comparison-operator GreaterThanOrEqualToThreshold \
  --dimensions Name=AppId,Value=$APP_ID \
  --evaluation-periods 1 \
  --alarm-actions arn:aws:sns:us-east-1:{ACCOUNT_ID}:Alerts
```

### 3. Configure Branch Protection

```bash
# Use GitHub CLI to set branch protection
gh api \
  --method PUT \
  -H "Accept: application/vnd.github+json" \
  -H "X-GitHub-Api-Version: 2022-11-28" \
  /repos/WambuguJoseph-14/My-Portfolio-Website/branches/main/protection \
  -f required_pull_requests=1 \
  -f required_status_checks_contexts:='["build"]' \
  -f enforce_admins=true
```

---

## Rollback Procedures

### Rollback to Previous Deployment

```bash
# Get deployment history
aws amplify list-deployments \
  --app-id $APP_ID \
  --branch-name main

# Rollback to specific deployment
aws amplify update-deployment \
  --app-id $APP_ID \
  --branch-name main \
  --deployment-id $PREVIOUS_DEPLOYMENT_ID
```

### Revert Code Changes

```bash
# Find last successful commit
git log --oneline --grep="SUCCESS"

# Revert to last good commit
git revert <commit-hash>

# Push to trigger rollback
git push origin main
```

---

## Maintenance Tasks

### Quarterly Tasks

- [ ] Rotate GitHub secrets
- [ ] Review IAM permissions
- [ ] Update OIDC thumbprint
- [ ] Audit CloudWatch alarms

### Monthly Tasks

- [ ] Review deployment logs
- [ ] Check for security vulnerabilities
- [ ] Monitor costs
- [ ] Update dependencies

### Weekly Tasks

- [ ] Review GitHub Actions workflows
- [ ] Check deployment success rates
- [ ] Monitor error rates

---

## Contact and Support

For issues or questions:
1. Check this runbook
2. Review GitHub Amplify Connection Guide
3. Check Security Configuration document
4. Create issue in repository

---

## Summary

This runbook covered:

1. ✅ Three methods for GitHub-Amplify connection
2. ✅ GitHub Actions workflow setup
3. ✅ Verification and testing
4. ✅ Troubleshooting guide
5. ✅ Post-deployment steps
6. ✅ Rollback procedures
7. ✅ Maintenance tasks

**Recommended Method**: Terraform for consistency and automation