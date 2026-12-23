# IAM Roles and Policies Deployment Instructions

## Overview

This guide provides step-by-step instructions for deploying the IAM configuration for AWS Amplify portfolio deployment with GitHub integration.

## Prerequisites

- AWS CLI configured with appropriate credentials
- GitHub repository: `WambuguJoseph-14/My-Portfolio-Website`
- AWS Account ID

## Deployment Methods

### Method 1: AWS CloudFormation (Recommended for most users)

#### Prerequisites
```bash
aws sts get-caller-identity
```

#### Deployment Steps

1. **Set environment variables:**
```bash
export ACCOUNT_ID=$(aws sts get-caller-identity --query "Account" --output text)
export ENVIRONMENT="production"  # or "staging", "development"
export REPOSITORY_NAME="WambuguJoseph-14/My-Portfolio-Website"
```

2. **Create the CloudFormation stack:**
```bash
aws cloudformation create-stack \
  --stack-name amplify-portfolio-iam-${ENVIRONMENT} \
  --template-body file://iam-roles-policies.json \
  --parameters \
    ParameterKey=AccountID,ParameterValue=${ACCOUNT_ID} \
    ParameterKey=Environment,ParameterValue=${ENVIRONMENT} \
    ParameterKey=RepositoryName,ParameterValue=${REPOSITORY_NAME} \
    ParameterKey=CloudFrontDistributionId,ParameterValue="" \
    ParameterKey=HostedZoneId,ParameterValue="" \
  --capabilities CAPABILITY_NAMED_IAM \
  --tags Key=Environment,Value=${ENVIRONMENT} Key=Application,Value=joseph-wambugu-portfolio
```

3. **Monitor stack creation:**
```bash
aws cloudformation wait stack-create-complete \
  --stack-name amplify-portfolio-iam-${ENVIRONMENT}

aws cloudformation describe-stacks \
  --stack-name amplify-portfolio-iam-${ENVIRONMENT} \
  --query "Stacks[0].Outputs"
```

4. **Update stack (if needed):**
```bash
aws cloudformation update-stack \
  --stack-name amplify-portfolio-iam-${ENVIRONMENT} \
  --template-body file://iam-roles-policies.json \
  --parameters \
    ParameterKey=AccountID,ParameterValue=${ACCOUNT_ID} \
    ParameterKey=Environment,ParameterValue=${ENVIRONMENT} \
    ParameterKey=RepositoryName,ParameterValue=${REPOSITORY_NAME} \
    ParameterKey=CloudFrontDistributionId,ParameterValue="" \
    ParameterKey=HostedZoneId,ParameterValue="" \
  --capabilities CAPABILITY_NAMED_IAM
```

### Method 2: Terraform (Recommended for infrastructure-as-code teams)

#### Prerequisites
- Terraform 1.0 or higher installed
- AWS provider configured

#### Deployment Steps

1. **Initialize Terraform:**
```bash
cd iam
terraform init
```

2. **Plan the deployment:**
```bash
terraform plan \
  -var "account_id=${ACCOUNT_ID}" \
  -var "environment=${ENVIRONMENT}" \
  -var "repository_name=${REPOSITORY_NAME}"
```

3. **Apply the configuration:**
```bash
terraform apply \
  -var "account_id=${ACCOUNT_ID}" \
  -var "environment=${ENVIRONMENT}" \
  -var "repository_name=${REPOSITORY_NAME}"
```

4. **Destroy (if needed):**
```bash
terraform destroy \
  -var "account_id=${ACCOUNT_ID}" \
  -var "environment=${ENVIRONMENT}" \
  -var "repository_name=${REPOSITORY_NAME}"
```

### Method 3: Manual AWS CLI Creation

#### Create Amplify Deployment Role

```bash
# Create the trust policy file
cat > trust-policy.json << EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::${ACCOUNT_ID}:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:${REPOSITORY_NAME}:*"
        }
      }
    },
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
  --role-name amplify-deployment-role-${ENVIRONMENT} \
  --assume-role-policy-document file://trust-policy.json \
  --description "IAM role for Amplify deployment with GitHub OIDC authentication"
```

#### Attach Policies to Role

```bash
# Create and attach the main deployment policy
aws iam create-policy \
  --policy-name amplify-deployment-policy-${ENVIRONMENT} \
  --policy-document file://amplify-deployment-role.json

aws iam attach-role-policy \
  --role-name amplify-deployment-role-${ENVIRONMENT} \
  --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/amplify-deployment-policy-${ENVIRONMENT}

# Create and attach read-only policy
aws iam create-policy \
  --policy-name amplify-read-only-policy-${ENVIRONMENT} \
  --policy-document file://amplify-read-only-role.json

aws iam attach-role-policy \
  --role-name amplify-read-only-role-${ENVIRONMENT} \
  --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/amplify-read-only-policy-${ENVIRONMENT}
```

## Post-Deployment Configuration

### 1. Configure GitHub OIDC Provider

```bash
# Get the IAM OIDC provider URL
ACCOUNT_ID=$(aws sts get-caller-identity --query "Account" --output text)

# Create OIDC provider (if not exists)
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com \
  --thumbprint-list A4362B77B83A4C3A8359D86C9B8429E66D366R42
```

### 2. Configure Amplify App

```bash
# Get the role ARN for Amplify
ROLE_ARN=$(aws iam get-role --role-name amplify-deployment-role-${ENVIRONMENT} --query "Role.Arn" --output text)

# Connect repository to Amplify (requires manual console setup or use AWS SDK)
# Console: https://console.aws.amazon.com/amplify
```

### 3. Configure Environment Variables

Set these in your GitHub repository secrets:
- `AWS_ACCESS_KEY_ID` (not needed when using OIDC)
- `AWS_SECRET_ACCESS_KEY` (not needed when using OIDC)
- `AWS_ROLE_ARN` = `arn:aws:iam::${ACCOUNT_ID}:role/amplify-deployment-role-${ENVIRONMENT}`
- `AWS_REGION` = `us-east-1` (or your preferred region)

## Verification

### Verify IAM Roles Created

```bash
# List roles
aws iam list-roles --query "Roles[?contains(RoleName, 'amplify-${ENVIRONMENT}')].RoleName"

# Get role details
aws iam get-role --role-name amplify-deployment-role-${ENVIRONMENT}

# List attached policies
aws iam list-attached-role-policies --role-name amplify-deployment-role-${ENVIRONMENT}
```

### Test Role Assumption

```bash
# Test assuming the role with GitHub OIDC
aws sts assume-role-with-web-identity \
  --role-arn arn:aws:iam::${ACCOUNT_ID}:role/amplify-deployment-role-${ENVIRONMENT} \
  --web-identity-token <GITHUB_TOKEN> \
  --duration-seconds 3600 \
  --issuer https://token.actions.githubusercontent.com
```

## Troubleshooting

### Common Issues

1. **Role creation fails with "Policy is not in the correct state"**
   - Wait for IAM role to be fully created before attaching policies

2. **GitHub Actions cannot assume role**
   - Verify OIDC provider is correctly configured
   - Check the trust policy condition matches your repository and branch

3. **Permission denied errors**
   - Review the attached policies
   - Check IAM access analyzer for forbidden actions

### Logs and Monitoring

```bash
# Check CloudTrail for IAM events
aws cloudtrail lookup-events \
  --lookup-attributes AttributeKey=ResourceName,AttributeValue=amplify-deployment-role-${ENVIRONMENT}

# Check CloudWatch Logs
aws logs describe-log-groups --log-group-name-prefix "/aws/amplify"
```

## Cleanup

### Remove IAM Roles (if needed)

```bash
# Detach policies first
aws iam detach-role-policy \
  --role-name amplify-deployment-role-${ENVIRONMENT} \
  --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/amplify-deployment-policy-${ENVIRONMENT}

# Delete policies
aws iam delete-policy \
  --policy-arn arn:aws:iam::${ACCOUNT_ID}:policy/amplify-deployment-policy-${ENVIRONMENT}

# Delete roles
aws iam delete-role \
  --role-name amplify-deployment-role-${ENVIRONMENT}
```

## Next Steps

1. [Configure Route 53 hosted zones](../route53/README.md)
2. [Set up AWS Amplify](../amplify/README.md)
3. [Configure CloudFront](../cloudfront/README.md)
4. [Set up monitoring](../monitoring/README.md)

## Support

For issues, check:
- [AWS Amplify Documentation](https://docs.aws.amazon.com/amplify/)
- [GitHub Actions OIDC Documentation](https://docs.github.com/en/actions/deployment/security-hardening-your-deployments/about-security-hardening-with-openid-connect)
- [IAM Best Practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)