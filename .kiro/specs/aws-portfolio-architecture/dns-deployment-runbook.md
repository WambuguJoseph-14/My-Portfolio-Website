# Route 53 DNS Deployment Runbook for Amplify

## Overview

This runbook provides step-by-step instructions for deploying Route 53 DNS configuration with Amplify distribution for the Joseph Wambugu portfolio website.

## Prerequisites

### Required Tools

- [AWS CLI](https://aws.amazon.com/cli/) (version 2.x)
- [Terraform](https://www.terraform.io/) (version 1.0+)
- [jq](https://stedolan.github.io/jq/) (JSON processor)
- [dig](https://linux.die.net/man/1/dig) (DNS lookup utility)
- [openssl](https://www.openssl.org/) (SSL/TLS toolkit)

### Required Information

- AWS account with appropriate permissions
- Route 53 hosted zones created
- ACM certificates requested
- Amplify app configured
- GitHub repository details

### Required IAM Permissions

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "route53:ListHostedZones",
        "route53:GetHostedZone",
        "route53:ChangeResourceRecordSets",
        "route53:CreateHealthCheck",
        "route53:GetHealthCheck",
        "route53:ListHealthChecks"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "acm:DescribeCertificate",
        "acm:ListCertificates",
        "acm:RequestCertificate"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "amplify:ListApps",
        "amplify:GetApp",
        "amplify:ListDomains"
      ],
      "Resource": "*"
    }
  ]
}
```

## Phase 1: Environment Setup

### Step 1.1: Configure AWS CLI

```bash
# Configure AWS CLI
aws configure

# Enter your AWS credentials
AWS Access Key ID: [YOUR_ACCESS_KEY]
AWS Secret Access Key: [YOUR_SECRET_KEY]
Default region name: us-east-1
Default output format: json
```

### Step 1.2: Set Environment Variables

```bash
# Set environment variables
export AWS_REGION="us-east-1"
export PRIMARY_DOMAIN="josephwambugu.com"
export STAGING_DOMAIN="staging.josephwambugu.com"
export ENVIRONMENT="production"
export GITHUB_OWNER="WambuguJoseph-14"
export GITHUB_REPO="My-Portfolio-Website"
```

### Step 1.3: Verify AWS Connectivity

```bash
# Verify AWS credentials
aws sts get-caller-identity

# Expected output should show your AWS account ID and user ARN
```

## Phase 2: Infrastructure Deployment

### Step 2.1: Navigate to Terraform Directory

```bash
cd ".kiro/specs/aws-portfolio-architecture/terraform"
```

### Step 2.2: Initialize Terraform

```bash
# Initialize Terraform
terraform init \
    -backend=false \
    -var="primary_domain=${PRIMARY_DOMAIN}" \
    -var="staging_domain=${STAGING_DOMAIN}" \
    -var="environment=${ENVIRONMENT}" \
    -var="github_owner=${GITHUB_OWNER}" \
    -var="github_repo=${GITHUB_REPO}" \
    -var="enable_ampify_app=true" \
    -var="enable_health_checks=true" \
    -var="enable_failover=true" \
    -var="enable_query_logging=true"
```

### Step 2.3: Validate Configuration

```bash
# Validate Terraform configuration
terraform validate

# Expected output: Success! The configuration is valid.
```

### Step 2.4: Review Plan

```bash
# Preview changes
terraform plan \
    -var="primary_domain=${PRIMARY_DOMAIN}" \
    -var="staging_domain=${STAGING_DOMAIN}" \
    -var="environment=${ENVIRONMENT}" \
    -var="github_owner=${GITHUB_OWNER}" \
    -var="github_repo=${GITHUB_REPO}" \
    -var="enable_ampify_app=true" \
    -var="enable_health_checks=true" \
    -var="enable_failover=true" \
    -var="enable_query_logging=true"
```

**Expected Output**:
- Route 53 Hosted Zones: 2 (primary + staging)
- Route 53 Records: ~15 (DNS records for both domains)
- ACM Certificates: 2 (primary + staging)
- Amplify Apps: 3 (primary + staging + backup)
- Health Checks: 8+ (HTTPS, HTTP, observers, failover)
- CloudWatch Log Groups: 1 (for query logging)

### Step 2.5: Apply Configuration

```bash
# Apply Terraform configuration
terraform apply \
    -var="primary_domain=${PRIMARY_DOMAIN}" \
    -var="staging_domain=${STAGING_DOMAIN}" \
    -var="environment=${ENVIRONMENT}" \
    -var="github_owner=${GITHUB_OWNER}" \
    -var="github_repo=${GITHUB_REPO}" \
    -var="enable_ampify_app=true" \
    -var="enable_health_checks=true" \
    -var="enable_failover=true" \
    -var="enable_query_logging=true" \
    -auto-approve
```

**Estimated Time**: 10-15 minutes

### Step 2.6: Verify Deployment

```bash
# Get Terraform outputs
terraform output

# Expected outputs:
# - primary_hosted_zone_id
# - primary_hosted_zone_name_servers
# - staging_hosted_zone_id
# - staging_hosted_zone_name_servers
# - primary_amplify_app_id
# - primary_amplify_default_domain
# - health_check_ids
# - cloudwatch_log_group_name
```

## Phase 3: Domain Configuration

### Step 3.1: Get Name Servers

```bash
# Get primary hosted zone name servers
PRIMARY_NS=$(terraform output -raw primary_hosted_zone_name_servers | tr ',' '\n')
echo "Primary Name Servers:"
echo "$PRIMARY_NS"

# Get staging hosted zone name servers
STAGING_NS=$(terraform output -raw staging_hosted_zone_name_servers | tr ',' '\n')
echo "Staging Name Servers:"
echo "$STAGING_NS"
```

### Step 3.2: Update Domain Name Servers

**If domain registered with AWS Route 53**:

```bash
# Get hosted zone ID
PRIMARY_ZONE_ID=$(terraform output -raw primary_hosted_zone_id)

# Update name servers
aws route53 change-resource-record-sets \
    --hosted-zone-id $PRIMARY_ZONE_ID \
    --change-batch '{
        "Changes": [{
            "Action": "UPSERT",
            "ResourceRecordSet": {
                "Name": "",
                "Type": "NS",
                "TTL": 300,
                "Records": ['"$PRIMARY_NS"']
            }
        }]
    }'
```

**If domain registered elsewhere**:

```bash
# Update name servers at your domain registrar
# This typically involves:
# 1. Logging into your domain registrar's control panel
# 2. Finding DNS/Name Server settings
# 3. Updating to the Route 53 name servers
# 4. Saving changes
```

### Step 3.3: Verify Name Server Changes

```bash
# Check if name servers have propagated
dig NS $PRIMARY_DOMAIN @8.8.8.8

# Expected output should match Route 53 name servers
```

## Phase 4: ACM Certificate Verification

### Step 4.1: Verify Certificate Status

```bash
# Get certificate ARN
CERT_ARN=$(aws acm list-certificates --query "CertificateSummaryList[?DomainName=='${PRIMARY_DOMAIN}'].CertificateArn" --output text)
echo "Certificate ARN: $CERT_ARN"

# Describe certificate
aws acm describe-certificate --certificate-arn $CERT_ARN

# Check validation status
aws acm describe-certificate --certificate-arn $CERT_ARN | jq '.Certificate.DomainValidationOptions'
```

### Step 4.2: Verify DNS Validation Records

```bash
# Get hosted zone ID
PRIMARY_ZONE_ID=$(terraform output -raw primary_hosted_zone_id)

# Check CNAME records for validation
aws route53 list-resource-record-sets \
    --hosted-zone-id $PRIMARY_ZONE_ID \
    --query "ResourceRecordSets[?Type=='CNAME']"
```

### Step 4.3: Complete Certificate Validation (if needed)

```bash
# If certificate is pending validation
aws acm request-certificate-validation \
    --certificate-arn $CERT_ARN \
    --validation-records '[
        {
            "Name": "_abc123.josephwambugu.com",
            "Type": "CNAME",
            "Value": "_xyz789.acm-validations.aws"
        }
    ]'

# Verify validation completed
aws acm describe-certificate --certificate-arn $CERT_ARN | jq '.Certificate.Status'
```

## Phase 5: Amplify Domain Configuration

### Step 5.1: Get Amplify App Details

```bash
# Get Amplify app ID
AMPLIFY_APP_ID=$(terraform output -raw primary_amplify_app_id)
echo "Amplify App ID: $AMPLIFY_APP_ID"

# Get Amplify default domain
AMPLIFY_DOMAIN=$(terraform output -raw primary_amplify_default_domain)
echo "Amplify Default Domain: $AMPLIFY_DOMAIN"
```

### Step 5.2: Configure Custom Domain in Amplify

```bash
# Add custom domain to Amplify
aws amplify create-domain-association \
    --app-id $AMPLIFY_APP_ID \
    --domain-name $PRIMARY_DOMAIN

# Wait for domain association to be created
aws amplify wait domain-association-created \
    --app-id $AMPLIFY_APP_ID \
    --domain-name $PRIMARY_DOMAIN
```

### Step 5.3: Verify Domain Association

```bash
# List domain associations
aws amplify list-domain-associations --app-id $AMPLIFY_APP_ID

# Get domain association details
aws amplify get-domain-association \
    --app-id $AMPLIFY_APP_ID \
    --domain-name $PRIMARY_DOMAIN
```

## Phase 6: Verification

### Step 6.1: DNS Resolution Test

```bash
# Test primary domain
echo "Testing primary domain:"
dig +short A $PRIMARY_DOMAIN @8.8.8.8

# Test staging domain
echo "Testing staging domain:"
dig +short A $STAGING_DOMAIN @8.8.8.8

# Test subdomains
echo "Testing www subdomain:"
dig +short CNAME www.$PRIMARY_DOMAIN @8.8.8.8
```

### Step 6.2: HTTPS Test

```bash
# Test HTTPS endpoint
curl -I https://$PRIMARY_DOMAIN

# Expected response: HTTP/2 200

# Test HTTP to HTTPS redirect
curl -I http://$PRIMARY_DOMAIN

# Expected response: HTTP/1.1 301 Moved Permanently
# Location: https://$PRIMARY_DOMAIN
```

### Step 6.3: Health Check Test

```bash
# List health checks
aws route53 list-health-checks --query "HealthChecks[].{ID:Id,Name:Name,Status:HealthCheckStatus}"

# Get health check status
HEALTH_CHECK_ID=$(terraform output -raw health_check_ids | jq -r '.primary_https')
aws route53 get-health-check-status --health-check-id $HEALTH_CHECK_ID
```

### Step 6.4: Amplify Deployment Test

```bash
# Check Amplify deployment status
aws amplify list-commits --app-id $AMPLIFY_APP_ID

# Check build status
aws amplify list-jobs --app-id $AMPLIFY_APP_ID
```

## Phase 7: Monitoring Setup

### Step 7.1: CloudWatch Alarms

```bash
# Create CloudWatch alarm for health check failures
aws cloudwatch put-metric-alarm \
    --alarm-name "Route53-Primary-HTTPS-Failure" \
    --alarm-description "Alert when primary HTTPS health check fails" \
    --metric-name HealthCheckStatus \
    --namespace AWS/Route53 \
    --statistic Average \
    --period 60 \
    --threshold 1 \
    --comparison-operator LessThanThreshold \
    --dimensions Name=healthcheck,Value=$(terraform output -raw health_check_ids | jq -r '.primary_https') \
    --evaluation-periods 1 \
    --alarm-actions arn:aws:sns:us-east-1:123456789012:notifications \
    --tags Key=Environment,Value=production

# Create CloudWatch alarm for high latency
aws cloudwatch put-metric-alarm \
    --alarm-name "Route53-Primary-Latency-High" \
    --alarm-description "Alert when primary latency exceeds 200ms" \
    --metric-name Latency \
    --namespace AWS/Route53 \
    --statistic Average \
    --period 60 \
    --threshold 200 \
    --comparison-operator GreaterThanThreshold \
    --dimensions Name=healthcheck,Value=$(terraform output -raw health_check_ids | jq -r '.primary_https') \
    --evaluation-periods 2 \
    --alarm-actions arn:aws:sns:us-east-1:123456789012:notifications \
    --tags Key=Environment,Value=production
```

### Step 7.2: Query Logging

```bash
# Verify query logging is enabled
aws route53 list-query-logs

# Check CloudWatch log group
aws logs describe-log-groups --log-group-name-prefix "/aws/route53/dns-queries"
```

## Phase 8: Post-Deployment Checklist

### DNS Configuration

- [ ] Primary domain (josephwambugu.com) resolves correctly
- [ ] Staging domain (staging.josephwambugu.com) resolves correctly
- [ ] Subdomains (www, blog) resolve correctly
- [ ] HTTPS working on all domains
- [ ] HTTP to HTTPS redirect working
- [ ] DNS TTL values configured appropriately

### Health Checks

- [ ] Primary HTTPS health check healthy
- [ ] Primary HTTP redirect health check healthy
- [ ] Multi-region observers configured
- [ ] Failover health check configured
- [ ] CloudWatch alarms created

### Amplify Integration

- [ ] Primary Amplify app configured
- [ ] Staging Amplify app configured
- [ ] Custom domains mapped
- [ ] SSL/TLS certificates validated
- [ ] CI/CD connected to GitHub

### Monitoring

- [ ] CloudWatch dashboards created
- [ ] Alarms configured for health checks
- [ ] Query logging enabled
- [ ] Cost monitoring set up

## Rollback Procedure

### If Deployment Fails

```bash
# 1. Stop further deployment
terraform apply -destroy -auto-approve

# 2. Remove Route 53 records manually if needed
aws route53 list-resource-record-sets --hosted-zone-id HOSTED_ZONE_ID

# 3. Delete ACM certificates
aws acm delete-certificate --certificate-arn CERTIFICATE_ARN

# 4. Clean up Amplify apps
aws amplify delete-app --app-id APP_ID

# 5. Verify cleanup
aws route53 list-hosted-zones
```

### Restore Previous Configuration

```bash
# 1. Update name servers back to previous registrar
# 2. Reconfigure DNS records in old DNS provider
# 3. Update SSL certificates in old hosting
# 4. Update Amplify configuration
```

## Troubleshooting

### Common Issues and Solutions

#### Issue: Domain not resolving

**Solution**:
1. Check name server configuration at registrar
2. Verify Route 53 hosted zone exists
3. Check DNS records are created
4. Wait for propagation (up to 60 minutes)

#### Issue: HTTPS not working

**Solution**:
1. Verify ACM certificate is validated
2. Check Amplify domain association
3. Verify SSL certificate matches domain
4. Test HTTPS endpoint directly

#### Issue: Health checks failing

**Solution**:
1. Check security group rules
2. Verify endpoint is accessible
3. Test HTTPS manually with curl
4. Check CloudWatch metrics

## Support

For issues not covered in this runbook:

- [AWS Route 53 Documentation](https://docs.aws.amazon.com/route53/)
- [AWS Amplify Documentation](https://docs.aws.amazon.com/amplify/)
- [AWS ACM Documentation](https://docs.aws.amazon.com/acm/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

## Maintenance

### Regular Maintenance Tasks

1. **Monthly**: Review CloudWatch metrics and logs
2. **Quarterly**: Update SSL certificates
3. **Annually**: Review DNS configuration and routing policies
4. **As needed**: Update Amplify configuration for content changes

### Backup and Recovery

1. Export Route 53 hosted zone configurations
2. Document current DNS setup
3. Maintain disaster recovery plan
4. Test failover procedures regularly

## Sign-off

- [ ] Deployment completed successfully
- [ ] DNS resolution verified
- [ ] HTTPS working on all domains
- [ ] Health checks healthy
- [ ] Monitoring configured
- [ ] Documentation updated