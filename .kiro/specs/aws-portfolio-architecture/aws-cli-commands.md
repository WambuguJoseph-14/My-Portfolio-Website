# AWS CLI Commands for AWS Portfolio Deployment

## Prerequisites

Install AWS CLI v2: https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html

Configure AWS CLI:
```bash
aws configure
```

## IAM Commands

### Create IAM Group for Portfolio Administrators

```bash
# Create the group
aws iam create-group --group-name PortfolioAdmins --path /portfolio/

# Attach Administrator policy
aws iam attach-group-policy \
  --group-name PortfolioAdmins \
  --policy-arn arn:aws:iam::aws:policy/AdministratorAccess

# Create a user and add to group
aws iam create-user --user-name joseph-admin
aws iam add-user-to-group --user-name joseph-admin --group-name PortfolioAdmins

# Create access key for the user
aws iam create-access-key --user-name joseph-admin
```

### Create IAM Role for Amplify Deployment

```bash
# Create trust policy document
cat > amplify-trust-policy.json << 'EOF'
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "amplify.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

# Create the role
aws iam create-role \
  --role-name amplify-deployment-role \
  --assume-role-policy-document file://amplify-trust-policy.json \
  --path /portfolio/

# Attach necessary policies
aws iam attach-role-policy \
  --role-name amplify-deployment-role \
  --policy-arn arn:aws:iam::aws:policy/AmplifyFullAccess

# Create and attach custom policy
aws iam create-policy \
  --policy-name AmplifyCustomDeploymentPolicy \
  --policy-document file://iam-policy-amplify-deployment.json

aws iam attach-role-policy \
  --role-name amplify-deployment-role \
  --policy-arn arn:aws:iam::{ACCOUNT_ID}:policy/AmplifyCustomDeploymentPolicy
```

### Create IAM Role for CI/CD (GitHub Actions OIDC)

```bash
# Create OIDC provider for GitHub Actions
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com \
  --thumbprint-list A031C46782E6E6C662C2C87C76DA9D1DB1256FA0

# Create trust policy document
cat > ci-cd-trust-policy.json << 'EOF'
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

# Create the role
aws iam create-role \
  --role-name ci-cd-role \
  --assume-role-policy-document file://ci-cd-trust-policy.json \
  --path /portfolio/
```

## Route 53 Commands

### Create Hosted Zones

```bash
# Create primary hosted zone for production
aws route53 create-hosted-zone \
  --name josephwambugu.com \
  --caller-reference $(date +%Y%m%d%H%M%S)

# Create secondary hosted zone for staging
aws route53 create-hosted-zone \
  --name staging.josephwambugu.com \
  --caller-reference $(date +%Y%m%d%H%M%S)

# List hosted zones
aws route53 list-hosted-zones
```

### Create DNS Records

```bash
# Get hosted zone ID
HOSTED_ZONE_ID=$(aws route53 list-hosted-zones --query 'HostedZones[?Name==`josephwambugu.com.`].Id' --output text | cut -d'/' -f3)

# Create A record for Amplify distribution
aws route53 change-resource-record-sets \
  --hosted-zone-id $HOSTED_ZONE_ID \
  --change-batch file://dns-record.json
```

Where `dns-record.json`:
```json
{
  "Comment": "Create A record for Amplify distribution",
  "Changes": [{
    "Action": "CREATE",
    "ResourceRecordSet": {
      "Name": "josephwambugu.com",
      "Type": "A",
      "AliasTarget": {
        "HostedZoneId": "Z2FDTNDATAQYW2",
        "DNSName": "d1234567890.cloudfront.net",
        "EvaluateTargetHealth": false
      }
    }
  }]
}
```

## Amplify Commands

### Create Amplify App

```bash
# Create Amplify app
aws amplify create-app \
  --name joseph-portfolio \
  --repository https://github.com/WambuguJoseph-14/My-Portfolio-Website \
  --branch master \
  --enable-auto-branch-creation

# List apps
aws amplify list-apps
```

### Configure Amplify Branch

```bash
# Create production branch
aws amplify create-branch \
  --app-id <APP_ID> \
  --branch-name main \
  --stage PRODUCTION \
  --enable-auto-build

# Create staging branch
aws amplify create-branch \
  --app-id <APP_ID> \
  --branch-name staging \
  --stage STAGING \
  --enable-auto-build
```

### Deploy to Amplify

```bash
# Start deployment
aws amplify start-deployment \
  --app-id <APP_ID> \
  --branch-name main \
  --job-type RELEASE

# Check deployment status
aws amplify get-deployment \
  --app-id <APP_ID> \
  --deployment-id <DEPLOYMENT_ID>
```

## Cross-Account Commands

### Assume Cross-Account Role

```bash
# Assume deployment role
aws sts assume-role \
  --role-arn arn:aws:iam::{TARGET_ACCOUNT_ID}:role/CrossAccountDeploymentRole \
  --external-id your-external-id \
  --role-session-name DeploymentSession

# Assume monitoring role
aws sts assume-role \
  --role-arn arn:aws:iam::{AUDIT_ACCOUNT_ID}:role/CrossAccountMonitoringRole \
  --role-session-name MonitoringSession
```

### Configure AWS CLI for Cross-Account Access

```bash
# Create profile for cross-account access
aws configure set profile.cross-account.role_arn arn:aws:iam::{TARGET_ACCOUNT_ID}:role/CrossAccountDeploymentRole
aws configure set profile.cross-account.source_profile default
aws configure set profile.cross-account.external_id your-external-id
aws configure set profile.cross-account.role_session_name cross-account-session

# Test cross-account access
aws sts get-caller-identity --profile cross-account
```

## CloudWatch Commands

### Create Alarms

```bash
# Create deployment failure alarm
aws cloudwatch put-metric-alarm \
  --alarm-name AmplifyDeploymentFailures \
  --alarm-description "Alarm for Amplify deployment failures" \
  --metric-name DeploymentFailure \
  --namespace AWS/Amplify \
  --statistic Sum \
  --period 300 \
  --threshold 1 \
  --comparison-operator GreaterThanOrEqualToThreshold \
  --dimensions Name=AppId,Value=<APP_ID> \
  --evaluation-periods 1 \
  --alarm-actions arn:aws:sns:us-east-1:{ACCOUNT_ID}:Alerts

# Create latency alarm
aws cloudwatch put-metric-alarm \
  --alarm-name CloudFrontHighLatency \
  --alarm-description "Alarm for high CloudFront latency" \
  --metric-name Latency \
  --namespace AWS/CloudFront \
  --statistic Average \
  --period 300 \
  --threshold 0.5 \
  --comparison-operator GreaterThanThreshold \
  --dimensions Name=DistributionId,Value=<DISTRIBUTION_ID> \
  --evaluation-periods 2 \
  --alarm-actions arn:aws:sns:us-east-1:{ACCOUNT_ID}:Alerts
```

### Create Dashboards

```bash
# Create portfolio monitoring dashboard
aws cloudwatch put-dashboard \
  --dashboard-name joseph-portfolio-dashboard \
  --dashboard-body '{
    "widgets": [
      {
        "type": "metric",
        "x": 0,
        "y": 0,
        "width": 6,
        "height": 6,
        "properties": {
          "metrics": [
            ["AWS/Amplify", "DeploymentDuration", "AppId", "<APP_ID>"]
          ],
          "period": 300,
          "stat": "Average",
          "region": "us-east-1",
          "title": "Deployment Duration"
        }
      },
      {
        "type": "metric",
        "x": 6,
        "y": 0,
        "width": 6,
        "height": 6,
        "properties": {
          "metrics": [
            ["AWS/CloudFront", "4xxErrorRate", "DistributionId", "<DISTRIBUTION_ID>"]
          ],
          "period": 300,
          "stat": "Average",
          "region": "us-east-1",
          "title": "4xx Error Rate"
        }
      }
    ]
  }'
```

## Cost and Billing Commands

### Get Cost Explorer Data

```bash
# Get daily cost for Amplify
aws ce get-cost-and-usage \
  --time-period Start=$(date -d '1 month ago' +%Y-%m-%d),End=$(date +%Y-%m-%d) \
  --granularity DAILY \
  --metrics BlendedCost UnblendedCost UsageQuantity \
  --group-by Service

# Get cost by tag
aws ce get-cost-and-usage \
  --time-period Start=$(date -d '1 month ago' +%Y-%m-%d),End=$(date +%Y-%m-%d) \
  --granularity MONTHLY \
  --metrics BlendedCost \
  --group-by Tag:Environment
```

## Security Commands

### Check IAM Policies

```bash
# List all policies
aws iam list-policies --scope Local

# Get policy version
aws iam get-policy-version \
  --policy-arn arn:aws:iam::{ACCOUNT_ID}:policy/AmplifyCustomDeploymentPolicy \
  --version-id v1
```

### Audit IAM Roles

```bash
# List roles with trust policies
aws iam list-roles --query 'Roles[?contains(AssumeRolePolicyDocument.Statement[0].Principal.Service, `amplify`) || contains(AssumeRolePolicyDocument.Statement[0].Principal.Federated, `oidc`)].{Name:RoleName, Arn:Arn}'

# Get role trust policy
aws iam get-role --role-name amplify-deployment-role --query 'Role.AssumeRolePolicyDocument'
```

## Verification Commands

### Verify IAM Role Configuration

```bash
# Verify role exists
aws iam get-role --role-name amplify-deployment-role

# Verify role policies
aws iam list-attached-role-policies --role-name amplify-deployment-role

# Verify trust relationship
aws iam get-role --role-name amplify-deployment-role --query 'Role.AssumeRolePolicyDocument'
```

### Verify Amplify Configuration

```bash
# Verify app exists
aws amplify get-app --app-id <APP_ID>

# Verify branch configuration
aws amplify get-branch --app-id <APP_ID> --branch-name main

# Verify domain binding
aws amplify get-domain-association --app-id <APP_ID> --domain-name josephwambugu.com
```

### Verify Route 53 Configuration

```bash
# Verify hosted zone
aws route53 get-hosted-zone --id <HOSTED_ZONE_ID>

# Verify DNS records
aws route53 list-resource-record-sets --hosted-zone-id <HOSTED_ZONE_ID>
```

## Troubleshooting Commands

### Check Amplify Logs

```bash
# Get deployment logs
aws logs filter-log-events \
  --log-group-name /aws/amplify/apps/<APP_ID> \
  --query 'events[].message'

# Get CloudWatch logs for specific date range
aws logs filter-log-events \
  --log-group-name /aws/amplify/apps/<APP_ID> \
  --start-time $(date -d '1 day ago' +%s)000
```

### Test Cross-Account Access

```bash
# Test assume role
aws sts assume-role \
  --role-arn arn:aws:iam::{TARGET_ACCOUNT_ID}:role/CrossAccountDeploymentRole \
  --role-session-name TestSession

# Verify credentials
aws sts get-caller-identity
```

## Quick Start Script

```bash
#!/bin/bash

# AWS Portfolio Deployment - Quick Start Script
# This script sets up the basic IAM infrastructure

set -e

ACCOUNT_ID=$(aws sts get-caller-identity --query 'Account' --output text)

# 1. Create Portfolio Administrators Group
echo "Creating Portfolio Administrators group..."
aws iam create-group --group-name PortfolioAdmins --path /portfolio/ || true
aws iam attach-group-policy \
  --group-name PortfolioAdmins \
  --policy-arn arn:aws:iam::aws:policy/AdministratorAccess

# 2. Create Amplify Deployment Role
echo "Creating Amplify Deployment Role..."
cat > /tmp/amplify-trust.json << EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "amplify.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

aws iam create-role \
  --role-name amplify-deployment-role \
  --assume-role-policy-document file:///tmp/amplify-trust.json \
  --path /portfolio/ || true

# 3. Attach Policies
echo "Attaching policies to Amplify role..."
aws iam attach-role-policy \
  --role-name amplify-deployment-role \
  --policy-arn arn:aws:iam::aws:policy/AmplifyFullAccess

echo "Setup complete!"
echo "Account ID: $ACCOUNT_ID"
echo "Role ARN: arn:aws:iam::$ACCOUNT_ID:role/portfolio/amplify-deployment-role"
```