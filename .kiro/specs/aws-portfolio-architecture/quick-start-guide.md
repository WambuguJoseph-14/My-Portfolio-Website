# Quick Start Guide - GitHub Amplify Integration

## Overview

Connect your GitHub repository to AWS Amplify for continuous deployment in under 15 minutes.

---

## Prerequisites

- AWS CLI configured
- Terraform installed (optional)
- GitHub repository: WambuguJoseph-14/My-Portfolio-Website

---

## Quick Deployment (5 Steps)

### Step 1: Navigate to Terraform Directory

```bash
cd ".kiro\specs\aws-portfolio-architecture\terraform"
```

### Step 2: Initialize Terraform

```bash
terraform init
```

### Step 3: Configure Variables

Create `terraform.tfvars`:

```hcl
account_id  = "YOUR_AWS_ACCOUNT_ID"
region      = "us-east-1"
environment = "production"
github_owner = "WambuguJoseph-14"
github_repo  = "My-Portfolio-Website"
```

### Step 4: Plan and Apply

```bash
terraform plan
terraform apply
```

### Step 5: Configure GitHub Secrets

In GitHub repository settings, add:

| Secret | Value |
|--------|-------|
| `AWS_ROLE_ARN` | From Terraform output |
| `AWS_AMPLIFY_APP_ID` | From Terraform output |
| `AWS_CLOUDFRONT_DISTRIBUTION_ID` | From Terraform output |

---

## Manual Deployment (10 Steps)

### Step 1: Create Amplify App

1. Go to AWS Amplify Console
2. Click "Get started"
3. Select "Host frontend"
4. Choose "GitHub"
5. Connect repository: WambuguJoseph-14/My-Portfolio-Website

### Step 2: Configure Branches

1. Select branches: `main`, `staging`
2. Configure build settings
3. Set environment variables

### Step 3: Create GitHub Actions Workflow

1. Create `.github/workflows/aws-amplify-deploy.yml`
2. Add workflow content from `iam/github-actions-workflow.yml`
3. Commit to repository

### Step 4: Configure GitHub Secrets

1. Repository Settings → Secrets and variables → Actions
2. Add required secrets

### Step 5: Set Branch Protection

1. Repository Settings → Branches
2. Add rules for `main` branch
3. Enable required approvals and status checks

### Step 6: Test Deployment

1. Push to `staging` branch
2. Monitor GitHub Actions
3. Verify staging deployment

### Step 7: Test Production

1. Create PR from staging to main
2. Merge to trigger production deployment
3. Verify production URL

### Step 8: Configure Webhook

1. Repository Settings → Webhooks
2. Add webhook for Amplify
3. Test webhook delivery

### Step 9: Set Up Monitoring

1. Configure CloudWatch alarms
2. Set up deployment notifications
3. Create monitoring dashboards

### Step 10: Verify Security

1. Review IAM permissions
2. Check secret rotation
3. Verify branch protection

---

## Common Commands

### AWS CLI

```bash
# Check Amplify app
aws amplify get-app --app-id {APP_ID}

# Check branches
aws amplify get-branch --app-id {APP_ID} --branch-name main

# List webhooks
aws codebuild list-webhooks

# View logs
aws amplify get-deployment \
  --app-id {APP_ID} \
  --branch-name main \
  --deployment-id {DEPLOYMENT_ID}
```

### Terraform

```bash
# Initialize
terraform init

# Validate
terraform validate

# Plan
terraform plan

# Apply
terraform apply

# Destroy
terraform destroy
```

### GitHub CLI

```bash
# List secrets
gh secret list

# Check branches
gh api /repos/{owner}/{repo}/branches

# List webhooks
gh repo webhook list
```

---

## Troubleshooting

### Deployment Failed

1. Check Amplify logs in AWS Console
2. Review GitHub Actions workflow logs
3. Verify IAM role permissions

### Webhook Not Working

1. Verify webhook URL: `https://amplify.amazonaws.com/webhook`
2. Check webhook secret
3. Test webhook manually in GitHub

### Permission Denied

1. Check IAM role trust policy
2. Verify OIDC provider configuration
3. Review attached policies

### Build Failed

1. Check Node.js version in Amplify
2. Verify dependencies in package.json
3. Review build logs

---

## Verification

### Check OIDC Provider

```bash
aws iam get-open-id-connect-provider \
  --open-id-connect-provider-arn arn:aws:iam::{ACCOUNT_ID}:oidc-provider/token.actions.githubusercontent.com
```

### Check Amplify App

```bash
aws amplify list-apps
```

### Check Branches

```bash
aws amplify list-branches --app-id {APP_ID}
```

### Check GitHub Actions

1. Go to repository Actions tab
2. Verify workflow runs
3. Check deployment status

---

## Costs

- Amplify Hosting: ~$10-20/month
- CloudFront: ~$0.50-2.00/month
- Route 53: ~$0.50/month
- ACM: Free (basic)

---

## Next Steps

1. Configure custom domain
2. Set up SSL certificates
3. Enable monitoring
4. Test end-to-end deployment

---

## Support

- [Connection Guide](./github-amplify-connection-guide.md)
- [Deployment Runbook](./github-amplify-deployment-runbook.md)
- [Security Guide](./github-amplify-security.md)

---

**Need Help?** Check the documentation or create an issue in the repository.