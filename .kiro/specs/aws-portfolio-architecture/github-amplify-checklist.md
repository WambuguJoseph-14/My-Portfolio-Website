# GitHub Amplify Integration Checklist

## Pre-Deployment

- [ ] AWS CLI installed and configured
- [ ] Terraform installed (optional)
- [ ] GitHub repository access
- [ ] AWS Account with required service quotas
- [ ] Repository: WambuguJoseph-14/My-Portfolio-Website
- [ ] Branches: main (production), staging (staging)

## IAM Configuration

### OIDC Provider
- [ ] GitHub OIDC provider created
- [ ] Provider URL: https://token.actions.githubusercontent.com
- [ ] Client ID: sts.amazonaws.com
- [ ] Thumbprint: A031C46782E6E6C662C2C87C76DA9D1DB1256FA0
- [ ] Trust policy configured correctly

### IAM Roles
- [ ] Amplify Deployment Role created
- [ ] Least-privilege policies attached
- [ ] OIDC authentication configured
- [ ] CloudFront invalidation permissions
- [ ] S3 deployment permissions
- [ ] Route 53 DNS validation permissions

### IAM Policies
- [ ] Amplify full access policy
- [ ] CloudFront invalidation policy
- [ ] S3 deployment policy
- [ ] Route 53 DNS validation policy
- [ ] ACM certificate management policy

## Amplify Configuration

### App Setup
- [ ] Amplify app created
- [ ] Repository connected
- [ ] Platform: WEB
- [ ] Build settings configured
- [ ] Custom rules configured
- [ ] Environment variables set

### Branch Configuration
- [ ] Production branch (main) created
- [ ] Staging branch (staging) created
- [ ] Auto-build enabled
- [ ] Environment variables configured
- [ ] Pull request previews enabled

### Domain Configuration (Optional)
- [ ] Custom domain registered
- [ ] Route 53 hosted zone created
- [ ] DNS records configured
- [ ] SSL certificate requested
- [ ] Domain association completed

## GitHub Actions Configuration

### Workflow File
- [ ] Workflow file created: `.github/workflows/aws-amplify-deploy.yml`
- [ ] Triggers configured correctly
- [ ] Jobs defined (build, test, deploy)
- [ ] Environment variables set
- [ ] Step-by-step deployment configured

### GitHub Secrets
- [ ] AWS_ROLE_ARN configured
- [ ] AWS_AMPLIFY_APP_ID configured
- [ ] AWS_CLOUDFRONT_DISTRIBUTION_ID configured
- [ ] AWS_DEFAULT_REGION configured

### Repository Secrets
- [ ] Secrets encrypted using GitHub
- [ ] Secrets rotated recently
- [ ] No secrets in repository history
- [ ] Secret scanning enabled

## Webhook Configuration

### Automatic (Terraform)
- [ ] Webhook created via Terraform
- [ ] Webhook URL configured
- [ ] Webhook secret set
- [ ] Events configured (push, PR)

### Manual
- [ ] Webhook created in GitHub
- [ ] Payload URL: https://amplify.amazonaws.com/webhook
- [ ] Content type: application/json
- [ ] Secret: Secure random string
- [ ] Events: Push events only

## Branch Protection

### Production (main)
- [ ] Branch protection rule created
- [ ] Require pull request enabled
- [ ] Require approvals configured (1 minimum)
- [ ] Required status checks configured
- [ ] Include administrators enabled
- [ ] Require linear history enabled
- [ ] Allow force pushes disabled

### Staging (staging)
- [ ] Branch protection rule created
- [ ] Require pull request recommended
- [ ] Required status checks configured
- [ ] Include administrators optional
- [ ] Allow force pushes disabled

## Monitoring Configuration

### CloudWatch
- [ ] Log group created: /aws/amplify/apps/{app-id}
- [ ] Alarms configured
- [ ] Dashboards created
- [ ] Metrics collection enabled
- [ ] Alert channels configured

### GitHub Actions
- [ ] Workflow runs monitored
- [ ] Failure notifications configured
- [ ] Deployment logs accessible
- [ ] Security scan results reviewed

## Deployment Testing

### Staging Deployment
- [ ] Push to staging branch tested
- [ ] Build process verified
- [ ] Deployment successful
- [ ] URL accessible: https://staging.josephwambugu.com
- [ ] SSL certificate valid

### Production Deployment
- [ ] Push to main branch tested
- [ ] Build process verified
- [ ] Deployment successful
- [ ] URL accessible: https://josephwambugu.com
- [ ] SSL certificate valid
- [ ] Cache invalidation working

### Manual Deployment
- [ ] Workflow dispatch tested
- [ ] Environment selection working
- [ ] Deployment parameters correct
- [ ] Manual rollback tested

## Security Verification

### Repository Security
- [ ] Secret scanning enabled
- [ ] Dependabot alerts enabled
- [ ] Code scanning enabled
- [ ] Branch protection active
- [ ] No secrets in code

### IAM Security
- [ ] Least privilege policies
- [ ] OIDC authentication working
- [ ] No long-lived credentials
- [ ] Role trust policies restricted
- [ ] Cross-account access limited

### Network Security
- [ ] HTTPS enforced
- [ ] SSL certificates valid
- [ ] WAF configured (optional)
- [ ] Shield Standard enabled
- [ ] CloudFront security headers configured

## Documentation

### Repository
- [ ] README.md updated
- [ ] Deployment documentation created
- [ ] Security documentation created
- [ ] Troubleshooting guide created

### AWS Console
- [ ] Amplify app documented
- [ ] IAM roles documented
- [ ] CloudWatch dashboards documented
- [ ] Resource tags consistent

### runbooks
- [ ] Deployment runbook created
- [ ] Rollback procedures documented
- [ ] Troubleshooting procedures documented
- [ ] Contact information updated

## Post-Deployment Tasks

### Monitoring
- [ ] CloudWatch alarms active
- [ ] GitHub Actions workflows running
- [ ] Deployment logs accessible
- [ ] Alert channels configured

### Optimization
- [ ] Cache invalidation optimized
- [ ] Build time minimized
- [ ] Deployment frequency reviewed
- [ ] Cost monitoring enabled

### Documentation
- [ ] Architecture diagram created
- [ ] Deployment flow documented
- [ ] Security controls documented
- [ ] Maintenance procedures documented

## Maintenance Schedule

### Daily
- [ ] Check deployment success rates
- [ ] Review error logs
- [ ] Monitor costs

### Weekly
- [ ] Review GitHub Actions workflows
- [ ] Check deployment metrics
- [ ] Monitor error rates

### Monthly
- [ ] Review IAM permissions
- [ ] Update dependencies
- [ ] Check for security vulnerabilities
- [ ] Monitor costs

### Quarterly
- [ ] Rotate GitHub secrets
- [ ] Review IAM policies
- [ ] Update OIDC thumbprint
- [ ] Audit CloudWatch alarms
- [ ] Security audit completed

## Verification Commands

### AWS CLI
```bash
# Verify OIDC provider
aws iam get-open-id-connect-provider \
  --open-id-connect-provider-arn arn:aws:iam::{ACCOUNT_ID}:oidc-provider/token.actions.githubusercontent.com

# Verify Amplify app
aws amplify get-app \
  --app-id {APP_ID}

# Verify branch configuration
aws amplify get-branch \
  --app-id {APP_ID} \
  --branch-name main

# Verify webhook
aws codebuild list-webhooks
```

### GitHub CLI
```bash
# Check repository secrets
gh secret list

# Check branch protection
gh api \
  /repos/{owner}/{repo}/branches/{branch}/protection

# Check webhooks
gh repo webhook list
```

## Rollback Procedures

### Immediate Actions
- [ ] Revoke compromised secrets
- [ ] Disable GitHub Actions workflows
- [ ] Revoke AWS credentials
- [ ] Invalidate OIDC tokens

### Deployment Rollback
- [ ] Identify last successful deployment
- [ ] Use Amplify console to rollback
- [ ] Push reverted code if needed
- [ ] Verify rollback successful

### Recovery
- [ ] Restore from backup if needed
- [ ] Update monitoring
- [ ] Document incident
- [ ] Update procedures

## Sign-off Checklist

### Deployment Approval
- [ ] Infrastructure team reviewed
- [ ] Security team approved
- [ ] Operations team notified
- [ ] Business stakeholders informed

### Final Verification
- [ ] All checklist items completed
- [ ] Documentation updated
- [ ] Testing completed
- [ ] Rollback procedures tested

### Post-Deployment
- [ ] Monitoring active
- [ ] Alerts configured
- [ ] Documentation complete
- [ ] Knowledge transfer completed

---

**Deployment Date**: _______________  
**Deployment Lead**: _______________  
**Sign-off**: _______________