# GitHub Amplify Integration

This directory contains configurations for connecting the GitHub repository to AWS Amplify for continuous deployment.

## Repository Information

- **Repository**: WambuguJoseph-14/My-Portfolio-Website
- **Branches**: main (production), staging (staging)
- **Framework**: React with Vite
- **Platform**: AWS Amplify Hosting

## What's Included

- ✅ Terraform configurations for infrastructure-as-code
- ✅ GitHub Actions workflow for CI/CD
- ✅ IAM roles and policies for secure deployment
- ✅ OIDC provider configuration for GitHub authentication
- ✅ Build specifications for Amplify
- ✅ Security and deployment documentation

## Quick Start

### Option 1: Using Terraform (Recommended)

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### Option 2: Using AWS Console

1. Navigate to AWS Amplify Console
2. Connect repository: WambuguJoseph-14/My-Portfolio-Website
3. Select branches: main, staging
4. Configure build settings
5. Deploy

### Option 3: Using AWS CLI

See the deployment runbook for detailed CLI commands.

## Documentation

| Document | Purpose |
|----------|---------|
| [Connection Guide](./github-amplify-connection-guide.md) | Step-by-step connection instructions |
| [Security Configuration](./github-amplify-security.md) | Security best practices |
| [Deployment Runbook](./github-amplify-deployment-runbook.md) | Detailed deployment procedures |
| [Terraform README](./terraform/README.md) | Infrastructure documentation |

## IAM Configuration

### Required IAM Permissions

- Amplify: `amplify:*`
- CloudFront: `cloudfront:CreateInvalidation`
- S3: `s3:GetObject`, `s3:PutObject`
- Route 53: `route53:GetChange`, `route53:ChangeResourceRecordSets`
- ACM: `acm:DescribeCertificate`

### OIDC Provider

- **URL**: https://token.actions.githubusercontent.com
- **Client ID**: sts.amazonaws.com
- **Thumbprint**: A031C46782E6E6C662C2C87C76DA9D1DB1256FA0

## GitHub Actions

### Workflow Triggers

- Push to `main` branch → Production deployment
- Push to `staging` branch → Staging deployment
- Manual trigger via GitHub Actions UI

### Required Secrets

| Secret | Description |
|--------|-------------|
| `AWS_ROLE_ARN` | IAM role ARN for deployment |
| `AWS_AMPLIFY_APP_ID` | Amplify app identifier |
| `AWS_CLOUDFRONT_DISTRIBUTION_ID` | CloudFront distribution ID |
| `AWS_DEFAULT_REGION` | AWS region (default: us-east-1) |

## Branch Protection

### Production Branch (main)

- ✅ Require pull request
- ✅ Require approvals (1 minimum)
- ✅ Require status checks
- ✅ Include administrators

### Staging Branch (staging)

- ✅ Require pull request (recommended)
- ✅ Require status checks

## Security

### Best Practices

1. Rotate GitHub secrets quarterly
2. Use least-privilege IAM roles
3. Enable branch protection rules
4. Monitor deployment logs
5. Audit IAM permissions regularly

### Security Features

- ✅ GitHub OIDC authentication (no stored credentials)
- ✅ Environment-specific deployments
- ✅ Branch protection rules
- ✅ Security scanning in CI
- ✅ CloudWatch monitoring

## Monitoring

### CloudWatch Log Groups

- `/aws/amplify/apps/{app-id}` - Amplify deployment logs
- `/aws/events` - EventBridge logs

### Metrics to Monitor

- Deployment duration
- Deployment failure rate
- Build time
- Cache invalidation success rate

## Troubleshooting

### Common Issues

1. **Deployment Failed**: Check Amplify logs in AWS Console
2. **Webhook Not Working**: Verify webhook configuration in GitHub
3. **Permission Denied**: Check IAM role trust policy
4. **Build Failed**: Review build logs in GitHub Actions

### Verification Commands

```bash
# Check OIDC provider
aws iam get-open-id-connect-provider --open-id-connect-provider-arn <arn>

# Check Amplify app
aws amplify get-app --app-id <app-id>

# Check branch configuration
aws amplify get-branch --app-id <app-id> --branch-name main
```

## Costs

### Estimated Monthly Costs

- Amplify Hosting: ~$10-20
- CloudFront: ~$0.50-2.00
- Route 53: ~$0.50
- ACM: Free (for basic certificates)

### Cost Optimization

- Use reserved instances for predictable traffic
- Implement cache invalidation efficiently
- Monitor usage with CloudWatch alarms

## Support

For issues or questions:

1. Check this documentation
2. Review the deployment runbook
3. Check GitHub Amplify Connection Guide
4. Create an issue in the repository

## Maintenance

### Weekly Tasks

- [ ] Review GitHub Actions workflows
- [ ] Check deployment success rates
- [ ] Monitor error rates

### Monthly Tasks

- [ ] Review deployment logs
- [ ] Check for security vulnerabilities
- [ ] Monitor costs
- [ ] Update dependencies

### Quarterly Tasks

- [ ] Rotate GitHub secrets
- [ ] Review IAM permissions
- [ ] Update OIDC thumbprint
- [ ] Audit CloudWatch alarms

## Next Steps

After connecting GitHub to Amplify:

1. Configure custom domain mapping
2. Set up SSL/TLS certificates
3. Enable branch-based deployments
4. Configure monitoring and alerts
5. Test end-to-end deployment flow

## Related Documentation

- [AWS Amplify Documentation](https://docs.aws.amazon.com/amplify/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

## License

This configuration is provided for the Joseph Wambugu Portfolio project.