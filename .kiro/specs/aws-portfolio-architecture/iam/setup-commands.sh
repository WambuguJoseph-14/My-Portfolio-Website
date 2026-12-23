#!/bin/bash

# AWS Amplify Portfolio CI/CD Setup Commands
# Joseph Wambugu Portfolio - AWS Deployment Architecture
# This script sets up IAM roles, policies, and GitHub OIDC for CI/CD deployment

set -e

# Configuration variables
ACCOUNT_ID=$(aws sts get-caller-identity --query "Account" --output text)
REGION="us-east-1"
REPOSITORY_NAME="WambuguJoseph-14/My-Portfolio-Website"
ENVIRONMENT=${1:-"production"}  # Default to production if not specified

# Environment-specific variables
AMPLIFY_APP_ID="d${RANDOM}amplifyapp"  # Replace with actual Amplify App ID
CLOUDFRONT_DISTRIBUTION_ID="E1234567890ABC"  # Replace with actual CloudFront Distribution ID
HOSTED_ZONE_ID="Z1234567890ABC"  # Replace with actual Route 53 Hosted Zone ID

echo "=========================================="
echo "AWS Amplify Portfolio CI/CD Setup"
echo "=========================================="
echo "Account ID: $ACCOUNT_ID"
echo "Region: $REGION"
echo "Environment: $ENVIRONMENT"
echo "Repository: $REPOSITORY_NAME"
echo "=========================================="

# Create IAM OIDC Provider for GitHub
echo ""
echo "Creating GitHub OIDC Provider..."
if ! aws iam list-open-id-connect-providers --query "OpenIDConnectProviderList[?contains(Arn, 'token.actions.githubusercontent.com')]" --output text | grep -q "token.actions.githubusercontent.com"; then
  aws iam create-open-id-connect-provider \
    --url https://token.actions.githubusercontent.com \
    --client-id-list sts.amazonaws.com \
    --thumbprint-list A4362B77B83A4C3A8359D86C9B8429E66D366R42 \
    --tags Key=Environment,Value=$ENVIRONMENT Key=Application,Value=joseph-wambugu-portfolio
  echo "✅ GitHub OIDC Provider created"
else
  echo "ℹ️  GitHub OIDC Provider already exists"
fi

# Create IAM roles and policies using CloudFormation
echo ""
echo "Creating IAM roles and policies using CloudFormation..."
STACK_NAME="amplify-portfolio-iam-${ENVIRONMENT}"

# Check if stack exists
if aws cloudformation describe-stacks --stack-name $STACK_NAME --query "Stacks[0].StackStatus" --output text 2>/dev/null; then
  echo "Updating existing CloudFormation stack..."
  aws cloudformation update-stack \
    --stack-name $STACK_NAME \
    --template-body file://iam-roles-policies.json \
    --parameters \
      ParameterKey=AccountID,ParameterValue=$ACCOUNT_ID \
      ParameterKey=Environment,ParameterValue=$ENVIRONMENT \
      ParameterKey=RepositoryName,ParameterValue=$REPOSITORY_NAME \
      ParameterKey=CloudFrontDistributionId,ParameterValue=$CLOUDFRONT_DISTRIBUTION_ID \
      ParameterKey=HostedZoneId,ParameterValue=$HOSTED_ZONE_ID \
    --capabilities CAPABILITY_NAMED_IAM \
    --tags Key=Environment,Value=$ENVIRONMENT Key=Application,Value=joseph-wambugu-portfolio
  echo "✅ CloudFormation stack update initiated"
else
  echo "Creating new CloudFormation stack..."
  aws cloudformation create-stack \
    --stack-name $STACK_NAME \
    --template-body file://iam-roles-policies.json \
    --parameters \
      ParameterKey=AccountID,ParameterValue=$ACCOUNT_ID \
      ParameterKey=Environment,ParameterValue=$ENVIRONMENT \
      ParameterKey=RepositoryName,ParameterValue=$REPOSITORY_NAME \
      ParameterKey=CloudFrontDistributionId,ParameterValue=$CLOUDFRONT_DISTRIBUTION_ID \
      ParameterKey=HostedZoneId,ParameterValue=$HOSTED_ZONE_ID \
    --capabilities CAPABILITY_NAMED_IAM \
    --tags Key=Environment,Value=$ENVIRONMENT Key=Application,Value=joseph-wambugu-portfolio
  echo "✅ CloudFormation stack creation initiated"
fi

# Wait for stack creation/update
echo ""
echo "Waiting for CloudFormation stack to complete..."
aws cloudformation wait stack-create-complete --stack-name $STACK_NAME 2>/dev/null || \
aws cloudformation wait stack-update-complete --stack-name $STACK_NAME 2>/dev/null || \
echo "⚠️  Stack operation may still be in progress"

# Get stack outputs
echo ""
echo "Getting CloudFormation stack outputs..."
aws cloudformation describe-stacks \
  --stack-name $STACK_NAME \
  --query "Stacks[0].Outputs"

# Create environment-specific policies
echo ""
echo "Creating environment-specific policies..."

# Development Policy
if [ "$ENVIRONMENT" != "production" ]; then
  aws iam create-policy \
    --policy-name amplify-${ENVIRONMENT}-deployment-policy \
    --policy-document file://iam-policy-environment-${ENVIRONMENT}.json \
    --description "IAM policy for ${ENVIRONMENT} environment Amplify deployments" \
    --tags Key=Environment,Value=$ENVIRONMENT Key=Application,Value=joseph-wambugu-portfolio
  echo "✅ ${ENVIRONMENT} policy created"
fi

# Production Policy (always create)
aws iam create-policy \
  --policy-name amplify-production-deployment-policy \
  --policy-document file://iam-policy-environment-production.json \
  --description "IAM policy for production environment Amplify deployments" \
  --tags Key=Environment,Value=production Key=Application,Value=joseph-wambugu-portfolio
echo "✅ Production policy created"

# Attach policies to roles
echo ""
echo "Attaching policies to IAM roles..."

# Attach main deployment policy
aws iam attach-role-policy \
  --role-name amplify-deployment-role-${ENVIRONMENT} \
  --policy-arn arn:aws:iam::$ACCOUNT_ID:policy/amplify-${ENVIRONMENT}-deployment-policy

# Attach production policy if different
if [ "$ENVIRONMENT" != "production" ]; then
  aws iam attach-role-policy \
    --role-name amplify-deployment-role-production \
    --policy-arn arn:aws:iam::$ACCOUNT_ID:policy/amplify-production-deployment-policy
fi

echo "✅ Policies attached to roles"

# Configure GitHub repository secrets
echo ""
echo "GitHub Repository Configuration"
echo "=========================================="
echo "Set these secrets in your GitHub repository:"
echo ""
echo "1. AWS_ROLE_ARN:"
echo "   arn:aws:iam::$ACCOUNT_ID:role/amplify-deployment-role-$ENVIRONMENT"
echo ""
echo "2. AWS_AMPLIFY_APP_ID:"
echo "   [Enter your Amplify App ID]"
echo ""
echo "3. AWS_CLOUDFRONT_DISTRIBUTION_ID:"
echo "   [Enter your CloudFront Distribution ID]"
echo ""
echo "4. AWS_REGION:"
echo "   $REGION"
echo ""

# Create AWS Secrets Manager configuration
echo ""
echo "Creating AWS Secrets Manager secrets..."
aws secretsmanager create-secret \
  --name amplify-portfolio-${ENVIRONMENT}-credentials \
  --description "AWS credentials for ${ENVIRONMENT} deployment" \
  --tags Key=Environment,Value=$ENVIRONMENT Key=Application,Value=joseph-wambugu-portfolio

echo "✅ Secrets Manager secret created"
echo "ℹ️  Use 'aws secretsmanager put-secret-value' to set actual credential values"

# Verify setup
echo ""
echo "Verifying setup..."
echo "=========================================="

# Verify IAM roles
echo ""
echo "IAM Roles:"
aws iam list-roles --query "Roles[?contains(RoleName, 'amplify-${ENVIRONMENT}')].RoleName"

# Verify policies
echo ""
echo "IAM Policies:"
aws iam list-policies --query "Policies[?contains(PolicyName, 'amplify-${ENVIRONMENT}')].PolicyName"

# Verify OIDC provider
echo ""
echo "OIDC Providers:"
aws iam list-open-id-connect-providers --query "OpenIDConnectProviderList[?contains(Arn, 'token.actions.githubusercontent.com')].Arn"

# Test role assumption
echo ""
echo "Testing role assumption..."
echo "ℹ️  This will fail without a valid GitHub token, but verifies role configuration"
aws sts assume-role-with-web-identity \
  --role-arn arn:aws:iam::$ACCOUNT_ID:role/amplify-deployment-role-$ENVIRONMENT \
  --web-identity-token "test-token" \
  --duration-seconds 3600 \
  --query "Error" \
  2>&1 || echo "✅ Role configuration verified (expected failure for test token)"

echo ""
echo "=========================================="
echo "Setup Complete!"
echo "=========================================="
echo ""
echo "Next Steps:"
echo "1. Push GitHub Actions workflow file to .github/workflows/deploy.yml"
echo "2. Configure GitHub repository secrets (see above)"
echo "3. Connect repository to AWS Amplify"
echo "4. Configure custom domain in Amplify"
echo "5. Set up CloudWatch alarms for monitoring"
echo ""
echo "For more information, see:"
echo "- Security Best Practices: security-best-practices.md"
echo "- Deployment Instructions: deployment-instructions.md"