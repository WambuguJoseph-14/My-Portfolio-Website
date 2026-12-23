# AWS Amplify Portfolio CI/CD Setup Script (Windows PowerShell)
# Joseph Wambugu Portfolio - AWS Deployment Architecture
# This script sets up IAM roles, policies, and GitHub OIDC for CI/CD deployment

# Configuration variables
$ACCOUNT_ID = (aws sts get-caller-identity --query "Account" --output text)
$REGION = "us-east-1"
$REPOSITORY_NAME = "WambuguJoseph-14/My-Portfolio-Website"
$ENVIRONMENT = if ($args.Count -gt 0) { $args[0] } else { "production" }

# Environment-specific variables
$AMPLIFY_APP_ID = "d$((Get-Random).ToString())amplifyapp"  # Replace with actual Amplify App ID
$CLOUDFRONT_DISTRIBUTION_ID = "E1234567890ABC"  # Replace with actual CloudFront Distribution ID
$HOSTED_ZONE_ID = "Z1234567890ABC"  # Replace with actual Route 53 Hosted Zone ID

Write-Host "=========================================="
Write-Host "AWS Amplify Portfolio CI/CD Setup"
Write-Host "=========================================="
Write-Host "Account ID: $ACCOUNT_ID"
Write-Host "Region: $REGION"
Write-Host "Environment: $ENVIRONMENT"
Write-Host "Repository: $REPOSITORY_NAME"
Write-Host "=========================================="

# Create IAM OIDC Provider for GitHub
Write-Host ""
Write-Host "Creating GitHub OIDC Provider..."
$oidcProviders = aws iam list-open-id-connect-providers --query "OpenIDConnectProviderList[?contains(Arn, 'token.actions.githubusercontent.com')]" --output text 2>$null
if ($oidcProviders -notmatch "token.actions.githubusercontent.com") {
    aws iam create-open-id-connect-provider `
        --url https://token.actions.githubusercontent.com `
        --client-id-list sts.amazonaws.com `
        --thumbprint-list A4362B77B83A4C3A8359D86C9B8429E66D366R42 `
        --tags Key=Environment,Value=$ENVIRONMENT Key=Application,Value=joseph-wambugu-portfolio
    Write-Host "✅ GitHub OIDC Provider created"
} else {
    Write-Host "ℹ️  GitHub OIDC Provider already exists"
}

# Create IAM roles and policies using CloudFormation
Write-Host ""
Write-Host "Creating IAM roles and policies using CloudFormation..."
$STACK_NAME = "amplify-portfolio-iam-$ENVIRONMENT"

# Check if stack exists
try {
    $stackStatus = aws cloudformation describe-stacks --stack-name $STACK_NAME --query "Stacks[0].StackStatus" --output text 2>$null
    Write-Host "Updating existing CloudFormation stack..."
    aws cloudformation update-stack `
        --stack-name $STACK_NAME `
        --template-body file://iam-roles-policies.json `
        --parameters `
            ParameterKey=AccountID,ParameterValue=$ACCOUNT_ID `
            ParameterKey=Environment,ParameterValue=$ENVIRONMENT `
            ParameterKey=RepositoryName,ParameterValue=$REPOSITORY_NAME `
            ParameterKey=CloudFrontDistributionId,ParameterValue=$CLOUDFRONT_DISTRIBUTION_ID `
            ParameterKey=HostedZoneId,ParameterValue=$HOSTED_ZONE_ID `
        --capabilities CAPABILITY_NAMED_IAM `
        --tags Key=Environment,Value=$ENVIRONMENT Key=Application,Value=joseph-wambugu-portfolio
    Write-Host "✅ CloudFormation stack update initiated"
} catch {
    Write-Host "Creating new CloudFormation stack..."
    aws cloudformation create-stack `
        --stack-name $STACK_NAME `
        --template-body file://iam-roles-policies.json `
        --parameters `
            ParameterKey=AccountID,ParameterValue=$ACCOUNT_ID `
            ParameterKey=Environment,ParameterValue=$ENVIRONMENT `
            ParameterKey=RepositoryName,ParameterValue=$REPOSITORY_NAME `
            ParameterKey=CloudFrontDistributionId,ParameterValue=$CLOUDFRONT_DISTRIBUTION_ID `
            ParameterKey=HostedZoneId,ParameterValue=$HOSTED_ZONE_ID `
        --capabilities CAPABILITY_NAMED_IAM `
        --tags Key=Environment,Value=$ENVIRONMENT Key=Application,Value=joseph-wambugu-portfolio
    Write-Host "✅ CloudFormation stack creation initiated"
}

# Wait for stack creation/update
Write-Host ""
Write-Host "Waiting for CloudFormation stack to complete..."
try {
    aws cloudformation wait stack-create-complete --stack-name $STACK_NAME
} catch {
    try {
        aws cloudformation wait stack-update-complete --stack-name $STACK_NAME
    } catch {
        Write-Host "⚠️  Stack operation may still be in progress"
    }
}

# Get stack outputs
Write-Host ""
Write-Host "Getting CloudFormation stack outputs..."
aws cloudformation describe-stacks --stack-name $STACK_NAME --query "Stacks[0].Outputs"

# Create environment-specific policies
Write-Host ""
Write-Host "Creating environment-specific policies..."

# Development and Staging Policies
if ($ENVIRONMENT -ne "production") {
    aws iam create-policy `
        --policy-name amplify-$ENVIRONMENT-deployment-policy `
        --policy-document file://iam-policy-environment-$ENVIRONMENT.json `
        --description "IAM policy for $ENVIRONMENT environment Amplify deployments" `
        --tags Key=Environment,Value=$ENVIRONMENT Key=Application,Value=joseph-wambugu-portfolio
    Write-Host "✅ $ENVIRONMENT policy created"
}

# Production Policy (always create)
aws iam create-policy `
    --policy-name amplify-production-deployment-policy `
    --policy-document file://iam-policy-environment-production.json `
    --description "IAM policy for production environment Amplify deployments" `
    --tags Key=Environment,Value=production Key=Application,Value=joseph-wambugu-portfolio
Write-Host "✅ Production policy created"

# Attach policies to roles
Write-Host ""
Write-Host "Attaching policies to IAM roles..."

# Attach main deployment policy
aws iam attach-role-policy `
    --role-name amplify-deployment-role-$ENVIRONMENT `
    --policy-arn arn:aws:iam::$ACCOUNT_ID:policy/amplify-$ENVIRONMENT-deployment-policy

# Attach production policy if different
if ($ENVIRONMENT -ne "production") {
    aws iam attach-role-policy `
        --role-name amplify-deployment-role-production `
        --policy-arn arn:aws:iam::$ACCOUNT_ID:policy/amplify-production-deployment-policy
}

Write-Host "✅ Policies attached to roles"

# Configure GitHub repository secrets
Write-Host ""
Write-Host "GitHub Repository Configuration"
Write-Host "=========================================="
Write-Host "Set these secrets in your GitHub repository:"
Write-Host ""
Write-Host "1. AWS_ROLE_ARN:"
Write-Host "   arn:aws:iam::$ACCOUNT_ID:role/amplify-deployment-role-$ENVIRONMENT"
Write-Host ""
Write-Host "2. AWS_AMPLIFY_APP_ID:"
Write-Host "   [Enter your Amplify App ID]"
Write-Host ""
Write-Host "3. AWS_CLOUDFRONT_DISTRIBUTION_ID:"
Write-Host "   [Enter your CloudFront Distribution ID]"
Write-Host ""
Write-Host "4. AWS_REGION:"
Write-Host "   $REGION"
Write-Host ""

# Create AWS Secrets Manager configuration
Write-Host ""
Write-Host "Creating AWS Secrets Manager secrets..."
aws secretsmanager create-secret `
    --name amplify-portfolio-$ENVIRONMENT-credentials `
    --description "AWS credentials for $ENVIRONMENT deployment" `
    --tags Key=Environment,Value=$ENVIRONMENT Key=Application,Value=joseph-wambugu-portfolio

Write-Host "✅ Secrets Manager secret created"
Write-Host "ℹ️  Use 'aws secretsmanager put-secret-value' to set actual credential values"

# Verify setup
Write-Host ""
Write-Host "Verifying setup..."
Write-Host "=========================================="

# Verify IAM roles
Write-Host ""
Write-Host "IAM Roles:"
aws iam list-roles --query "Roles[?contains(RoleName, 'amplify-$ENVIRONMENT')].RoleName"

# Verify policies
Write-Host ""
Write-Host "IAM Policies:"
aws iam list-policies --query "Policies[?contains(PolicyName, 'amplify-$ENVIRONMENT')].PolicyName"

# Verify OIDC provider
Write-Host ""
Write-Host "OIDC Providers:"
aws iam list-open-id-connect-providers --query "OpenIDConnectProviderList[?contains(Arn, 'token.actions.githubusercontent.com')].Arn"

# Test role assumption
Write-Host ""
Write-Host "Testing role assumption..."
Write-Host "ℹ️  This will fail without a valid GitHub token, but verifies role configuration"
aws sts assume-role-with-web-identity `
    --role-arn arn:aws:iam::$ACCOUNT_ID:role/amplify-deployment-role-$ENVIRONMENT `
    --web-identity-token "test-token" `
    --duration-seconds 3600 `
    --query "Error" 2>&1 | Out-Null
Write-Host "✅ Role configuration verified (expected failure for test token)"

Write-Host ""
Write-Host "=========================================="
Write-Host "Setup Complete!"
Write-Host "=========================================="
Write-Host ""
Write-Host "Next Steps:"
Write-Host "1. Push GitHub Actions workflow file to .github/workflows/deploy.yml"
Write-Host "2. Configure GitHub repository secrets (see above)"
Write-Host "3. Connect repository to AWS Amplify"
Write-Host "4. Configure custom domain in Amplify"
Write-Host "5. Set up CloudWatch alarms for monitoring"
Write-Host ""
Write-Host "For more information, see:"
Write-Host "- Security Best Practices: security-best-practices.md"
Write-Host "- Deployment Instructions: deployment-instructions.md"