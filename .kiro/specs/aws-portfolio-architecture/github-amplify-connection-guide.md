# GitHub Amplify Connection Guide

## Overview

This guide provides step-by-step instructions for connecting the GitHub repository to AWS Amplify for continuous deployment.

**Repository**: WambuguJoseph-14/My-Portfolio-Website  
**Branches**: main (production), staging (pre-production)  
**Architecture**: GitHub → Amplify → CloudFront

---

## Prerequisites

1. **AWS Account**: Ensure you have an active AWS account
2. **GitHub Repository**: WambuguJoseph-14/My-Portfolio-Website
3. **AWS CLI**: Installed and configured
4. **Terraform**: Installed (optional, for IaC deployment)

---

## Method 1: Using Terraform (Recommended)

### Step 1: Configure AWS Credentials

```bash
aws configure
```

### Step 2: Initialize and Apply Terraform

```bash
cd .kiro/specs/aws-portfolio-architecture/terraform

# Initialize Terraform
terraform init

# Preview changes
terraform plan \
  -var="github_owner=WambuguJoseph-14" \
  -var="github_repo=My-Portfolio-Website" \
  -var="environment=production"

# Apply configuration
terraform apply \
  -var="github_owner=WambuguJoseph-14" \
  -var="github_repo=My-Portfolio-Website" \
  -var="environment=production"
```

### Step 3: Retrieve Amplify App Information

```bash
# Get Amplify app ID
terraform output primary_amplify_app_id

# Get default domain
terraform output primary_amplify_default_domain
```

---

## Method 2: Using AWS CLI

### Step 1: Create GitHub OIDC Provider

```bash
# Create OIDC provider for GitHub Actions
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com \
  --thumbprint-list A031C46782E6E6C662C2C87C76DA9D1DB1256FA0
```

### Step 2: Create Amplify App

```bash
# Create Amplify app
aws amplify create-app \
  --name joseph-portfolio \
  --repository https://github.com/WambuguJoseph-14/My-Portfolio-Website \
  --platform WEB \
  --description "Joseph Wambugu Portfolio Website"

# Note the app-id from the output
APP_ID="your-app-id-here"
```

### Step 3: Create Production Branch

```bash
# Create production branch
aws amplify create-branch \
  --app-id $APP_ID \
  --branch-name main \
  --stage PRODUCTION \
  --enable-auto-build \
  --environment-variables NODE_ENV=production
```

### Step 4: Create Staging Branch

```bash
# Create staging branch
aws amplify create-branch \
  --app-id $APP_ID \
  --branch-name staging \
  --stage STAGING \
  --enable-auto-build \
  --environment-variables NODE_ENV=staging
```

---

## Method 3: Using AWS Console

### Step 1: Create Amplify App

1. Navigate to **AWS Amplify**
2. Click **Get started** under "Deploy"
3. Select **Host frontend**
4. Choose **GitHub**
5. Click **Connect branches**

### Step 2: Connect GitHub Repository

1. Authorize AWS to access your GitHub account
2. Select repository: **WambuguJoseph-14/My-Portfolio-Website**
3. Select branches:
   - **main** (Production)
   - **staging** (Staging)

### Step 3: Configure Build Settings

**Production Branch (main):**
- Amplify managed hosting: Enabled
- Auto-build: Enabled
- Environment variables:
  - `NODE_ENV`: `production`

**Staging Branch (staging):**
- Amplify managed hosting: Enabled
- Auto-build: Enabled
- Environment variables:
  - `NODE_ENV`: `staging`

### Step 4: Deploy Application

1. Click **Save and deploy**
2. Wait for initial deployment to complete

---

## GitHub Webhook Configuration

### Automatic Webhook Setup (Terraform)

The Terraform configuration automatically creates a webhook for the Amplify app.

### Manual Webhook Setup

1. Go to GitHub repository: **WambuguJoseph-14/My-Portfolio-Website**
2. Navigate to **Settings** → **Webhooks**
3. Click **Add webhook**
4. Configure:
   - **Payload URL**: `https://amplify.amazonaws.com/webhook`
   - **Content type**: `application/json`
   - **Secret**: Generate a secure secret (e.g., using `openssl rand -hex 20`)
   - **Events**: Select "Just the push event"

### Verify Webhook

```bash
# List webhooks for the repository
gh repo webhook list --json url,event

# Test webhook delivery
gh repo webhook test <webhook-id>
```

---

## IAM Configuration

### OIDC Provider Configuration

The GitHub OIDC provider enables GitHub Actions to assume AWS roles without storing credentials.

**Provider URL**: `https://token.actions.githubusercontent.com`  
**Client ID**: `sts.amazonaws.com`  
**Thumbprint**: `A031C46782E6E6C662C2C87C76DA9D1DB1256FA0`

### IAM Role Trust Policy

The Amplify deployment role uses the following trust policy:

```json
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
```

---

## Environment Variables

Set the following GitHub secrets:

| Secret Name | Description | Required |
|-------------|-------------|----------|
| `AWS_ROLE_ARN` | IAM role ARN for Amplify deployment | Yes |
| `AWS_AMPLIFY_APP_ID` | Amplify app ID | Yes |
| `AWS_CLOUDFRONT_DISTRIBUTION_ID` | CloudFront distribution ID | Yes |
| `AWS_DEFAULT_REGION` | AWS region | Yes (default: us-east-1) |

### Configure GitHub Secrets

1. Go to repository **Settings** → **Secrets and variables** → **Actions**
2. Click **New repository secret**
3. Add each required secret

---

## Branch Protection Rules

### Production Branch (main)

1. Go to repository **Settings** → **Branches**
2. Click **Add rule** for branch pattern: `main`
3. Configure:
   - ✅ Require a pull request before merging
   - ✅ Require approvals (1 reviewer minimum)
   - ✅ Require status checks to pass before merging
   - ✅ Require linear history
   - ✅ Include administrators

### Staging Branch (staging)

1. Go to repository **Settings** → **Branches**
2. Click **Add rule** for branch pattern: `staging`
3. Configure:
   - ✅ Require a pull request before merging
   - ✅ Require status checks to pass before merging
   - Include administrators (optional)

---

## CI/CD Workflow

### Push to Staging Branch

1. Push changes to `staging` branch
2. GitHub Actions automatically triggers deployment
3. Amplify builds and deploys to staging environment
4. URL: `https://staging.josephwambugu.com`

### Push to Production Branch

1. Create and merge pull request from staging to main
2. GitHub Actions automatically triggers deployment
3. Amplify builds and deploys to production environment
4. URL: `https://josephwambugu.com`

### Manual Deployment

1. Go to GitHub Actions workflow
2. Click **Run workflow**
3. Select branch and environment
4. Click **Run workflow**

---

## Monitoring and Logging

### Amplify Deployment Logs

```bash
# View deployment logs
aws amplify get-deployment \
  --app-id $APP_ID \
  --branch-name main \
  --deployment-id $DEPLOYMENT_ID
```

### CloudWatch Logs

```bash
# View Amplify logs
aws logs filter-log-events \
  --log-group-name /aws/amplify/apps/$APP_ID
```

### GitHub Actions Logs

1. Go to repository **Actions** tab
2. Select workflow run
3. View logs for each job

---

## Troubleshooting

### Deployment Fails

1. Check Amplify app configuration
2. Verify branch settings
3. Review GitHub Actions logs
4. Check IAM role permissions

### Webhook Not Triggering

1. Verify webhook URL is correct
2. Check webhook secret matches
3. Test webhook manually
4. Review webhook delivery logs

### Permission Denied

1. Verify IAM role trust policy
2. Check OIDC provider configuration
3. Review role attached policies
4. Test role assumption manually

---

## Verification Checklist

- [ ] GitHub repository connected to Amplify
- [ ] Production branch (main) configured
- [ ] Staging branch (staging) configured
- [ ] GitHub OIDC provider created
- [ ] IAM role with correct permissions
- [ ] Webhook configured and working
- [ ] CI/CD workflow running successfully
- [ ] SSL certificate configured
- [ ] Custom domain mapped (if applicable)
- [ ] Monitoring and alerting configured

---

## Additional Resources

- [AWS Amplify Documentation](https://docs.aws.amazon.com/amplify/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [IAM OIDC Providers](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_providers_oidc.html)
- [CloudFront Cache Invalidation](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/Invalidation.html)