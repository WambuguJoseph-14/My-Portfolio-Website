# IAM Configuration for AWS Amplify Portfolio Deployment

## Overview

This directory contains IAM roles, policies, and configuration files for deploying Joseph Wambugu's portfolio website using AWS Amplify with GitHub integration.

## Files Structure

```
iam/
├── README.md                           # This file
├── deployment-instructions.md          # Step-by-step deployment guide
├── security-considerations.md          # Security best practices and guidelines
├── least-privilege-readme.md           # Least-privilege controls overview
├── least-privilege-implementation-guide.md # Implementation guide
├── security-best-practices-least-privilege.md # Security best practices
├── iam-roles-policies.json            # AWS CloudFormation template
├── iam-terraform.tf                   # Terraform configuration
├── iam-policy-least-privilege-deployment.json # Least-privilege deployment policy
├── iam-policy-least-privilege-monitoring.json # Least-privilege monitoring policy
├── iam-policy-least-privilege-certificate.json # Certificate management policy
├── iam-permission-boundary.json       # Permission boundary
├── s3-bucket-policy.json              # S3 bucket policy
├── s3-public-access-block.json        # S3 public access block
├── scps-for-organizations.json        # Service control policies
├── amplify-deployment-role.json       # Deployment role policy
├── amplify-deployment-trust-policy.json
├── amplify-read-only-role.json        # Read-only role policy
├── amplify-read-only-trust-policy.json
├── github-oidc-policy.json            # GitHub OIDC permissions
├── cloudfront-invalidation-policy.json
├── route53-dns-validation-policy.json
└── cloudwatch-monitoring-policy.json
```

## What's Included

### IAM Roles

1. **AmplifyDeploymentRole** - For automated deployments from GitHub Actions
   - Full Amplify access
   - CloudFront invalidation
   - S3 access for artifacts
   - Route 53 DNS validation
   - ACM certificate management

2. **AmplifyReadOnlyRole** - For monitoring and debugging
   - Read-only Amplify access
   - CloudWatch logs read access
   - CloudFront read access
   - Route 53 read access

### IAM Policies

1. **GitHubOIDCProviderPolicy** - GitHub Actions authentication
2. **CloudFrontInvalidationPolicy** - Cache invalidation (separate for least privilege)
3. **Route53DNSValidationPolicy** - DNS validation for ACM certificates
4. **CloudWatchMonitoringPolicy** - Monitoring and alerting access

## Least-Privilege Access Controls

### Overview

We have implemented comprehensive least-privilege access controls following AWS security best practices. This ensures minimal necessary permissions for all operations.

### Features

- **Resource-specific permissions** - No wildcard resources
- **Session duration limits** - Short-lived sessions (1-2 hours)
- **Permission boundaries** - Maximum permissions defined
- **Read-only monitoring** - No write permissions for monitoring
- **S3 security** - Public access blocked, encryption required
- **Service control policies** - Organizational governance

### Documentation

- **[least-privilege-readme.md](./least-privilege-readme.md)** - Overview of least-privilege controls
- **[least-privilege-implementation-guide.md](./least-privilege-implementation-guide.md)** - Step-by-step implementation guide
- **[security-best-practices-least-privilege.md](./security-best-practices-least-privilege.md)** - Security best practices

### Policy Files

- `iam-policy-least-privilege-deployment.json` - Deployment policy
- `iam-policy-least-privilege-monitoring.json` - Monitoring policy
- `iam-policy-least-privilege-certificate.json` - Certificate policy
- `iam-permission-boundary.json` - Permission boundary
- `s3-bucket-policy.json` - S3 bucket policy
- `s3-public-access-block.json` - S3 public access block
- `scps-for-organizations.json` - Service control policies

### Terraform Modules

- `terraform/iam-policy-least-privilege-deployment.tf` - Deployment policy (Terraform)
- `terraform/iam-policy-least-privilege-monitoring.tf` - Monitoring policy (Terraform)
- `terraform/iam-permission-boundary.tf` - Permission boundary (Terraform)
- `terraform/s3-bucket-policy.tf` - S3 bucket policy (Terraform)
- `terraform/iam-least-privilege.tf` - Complete setup (Terraform)

## Quick Start

### Using CloudFormation (Recommended)

```bash
# Set environment variables
export ACCOUNT_ID=$(aws sts get-caller-identity --query "Account" --output text)
export ENVIRONMENT="production"

# Deploy
aws cloudformation create-stack \
  --stack-name amplify-portfolio-iam-${ENVIRONMENT} \
  --template-body file://iam-roles-policies.json \
  --parameters \
    ParameterKey=AccountID,ParameterValue=${ACCOUNT_ID} \
    ParameterKey=Environment,ParameterValue=${ENVIRONMENT} \
    ParameterKey=RepositoryName,ParameterValue="WambuguJoseph-14/My-Portfolio-Website" \
    ParameterKey=CloudFrontDistributionId,ParameterValue="" \
    ParameterKey=HostedZoneId,ParameterValue="" \
  --capabilities CAPABILITY_NAMED_IAM
```

### Using Terraform

```bash
cd iam
terraform init
terraform apply \
  -var "account_id=${ACCOUNT_ID}" \
  -var "environment=${ENVIRONMENT}" \
  -var "repository_name=WambuguJoseph-14/My-Portfolio-Website"
```

## Key Features

✅ **Principle of Least Privilege**
- Resource-specific permissions
- Restricted actions and resources
- Separate policies for different concerns

✅ **GitHub OIDC Integration**
- Secure authentication without secrets
- Repository and branch restrictions
- Token-based access

✅ **Environment Separation**
- Production, staging, development support
- Environment-specific role names
- Scalable architecture

✅ **Security Hardening**
- Short session durations
- CloudTrail integration
- Comprehensive logging

## Deployment Checklist

### Pre-Deployment
- [ ] AWS CLI configured with appropriate credentials
- [ ] GitHub repository created and accessible
- [ ] AWS Account ID identified
- [ ] CloudFront distribution ID (optional)
- [ ] Route 53 hosted zone ID (optional)

### Deployment
- [ ] Deploy IAM roles using CloudFormation or Terraform
- [ ] Configure GitHub OIDC provider
- [ ] Verify role creation
- [ ] Test role assumption

### Post-Deployment
- [ ] Configure Amplify app
- [ ] Set up GitHub repository secrets
- [ ] Configure deployment webhooks
- [ ] Set up monitoring and alerting

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     GITHUB REPOSITORY                       │
│                 WambuguJoseph-14/My-Portfolio-Website       │
└─────────────────────────────────────────────────────────────┘
                              │
                              │ GitHub Actions (OIDC)
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    IAM OIDC PROVIDER                        │
│            token.actions.githubusercontent.com              │
└─────────────────────────────────────────────────────────────┘
                              │
                              │ AssumeRoleWithWebIdentity
                              ▼
┌─────────────────────────────────────────────────────────────┐
│              IAM ROLES & POLICIES                           │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  AmplifyDeploymentRole                              │   │
│  │  - Full Amplify access                              │   │
│  │  - CloudFront invalidation                          │   │
│  │  - S3 access for artifacts                          │   │
│  │  - Route 53 DNS validation                          │   │
│  │  - ACM certificate management                       │   │
│  └─────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  AmplifyReadOnlyRole                                │   │
│  │  - Read-only Amplify access                         │   │
│  │  - CloudWatch logs read access                      │   │
│  │  - CloudFront read access                           │   │
│  └─────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
                              │
                              │ Role Assumption
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                 AWS SERVICES                                │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  AWS Amplify                                        │   │
│  │  - Automated builds and deployments                 │   │
│  │  - Global CDN distribution                          │   │
│  └─────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Amazon CloudFront                                  │   │
│  │  - Edge location caching                            │   │
│  │  - Global content delivery                          │   │
│  └─────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Amazon S3                                          │   │
│  │  - Deployment artifacts                             │   │
│  │  - Static website hosting                           │   │
│  └─────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  Amazon Route 53                                    │   │
│  │  - DNS management                                   │   │
│  │  - Health checks                                    │   │
│  └─────────────────────────────────────────────────────┘   │
│  ┌─────────────────────────────────────────────────────┐   │
│  │  AWS Certificate Manager                            │   │
│  │  - SSL/TLS certificates                             │   │
│  │  - Automatic renewal                                │   │
│  └─────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

## Security Considerations

### Key Security Features

1. **Principle of Least Privilege**: Only necessary permissions granted
2. **Resource-Level Permissions**: Specific ARNs for all resources
3. **GitHub OIDC**: No long-lived credentials stored
4. **Session Durations**: Short-lived sessions (1-12 hours)
5. **Audit Logging**: CloudTrail integration for all actions
6. **Environment Separation**: Different roles per environment

### See Also
- [Security Considerations](security-considerations.md) - Detailed security guidelines
- [IAM Best Practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)

## Troubleshooting

### Common Issues

1. **Role creation fails**
   - Verify AWS CLI credentials
   - Check IAM service limits
   - Review CloudTrail logs

2. **GitHub Actions cannot assume role**
   - Verify OIDC provider configuration
   - Check repository name in trust policy
   - Ensure correct branch restrictions

3. **Permission denied errors**
   - Verify attached policies
   - Check resource ARNs
   - Review IAM access analyzer

### Logs and Monitoring

```bash
# Check CloudTrail for IAM events
aws cloudtrail lookup-events \
  --lookup-attributes AttributeKey=ResourceName,AttributeValue=amplify-deployment-role

# Check CloudWatch Logs
aws logs describe-log-groups --log-group-name-prefix "/aws/amplify"
```

## Next Steps

After deploying IAM roles:

1. **Configure Route 53** - Set up DNS hosted zones
2. **Configure Amplify** - Connect GitHub repository
3. **Configure CloudFront** - Optimize caching and performance
4. **Set up Monitoring** - Configure CloudWatch alerts
5. **Deploy Application** - Push to GitHub for automated deployment

## Documentation

- [Deployment Instructions](deployment-instructions.md) - Detailed deployment steps
- [Security Considerations](security-considerations.md) - Security best practices
- [AWS Amplify Docs](https://docs.aws.amazon.com/amplify/)
- [GitHub Actions OIDC](https://docs.github.com/en/actions/deployment/security-hardening-your-deployments/about-security-hardening-with-openid-connect)

## Support

For issues:
- Check documentation in this directory
- Review AWS documentation links
- Contact infrastructure team

## License

This configuration is provided as-is for Joseph Wambugu's portfolio website deployment.