# Route 53 Hosted Zone Deployment Guide for Joseph Wambugu Portfolio

## Overview

This guide provides step-by-step instructions for deploying Route 53 hosted zones for the Joseph Wambugu portfolio website.

## Prerequisites

- AWS CLI installed and configured
- Terraform installed
- Access to AWS account with appropriate permissions
- Domain registered (or ready for registration)

## Architecture Summary

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    AWS Route 53                                          │
│                                                                          │
│  Primary Hosted Zone: josephwambugu.com                                  │
│  └─ A Record (IPv4) → CloudFront Distribution                           │
│  └─ AAAA Record (IPv6) → CloudFront Distribution                        │
│  └─ TXT Records → ACM Certificate Validation                            │
│                                                                          │
│  Staging Hosted Zone: staging.josephwambugu.com                         │
│  └─ A Record (IPv4) → Staging CloudFront Distribution                   │
│  └─ TXT Records → ACM Certificate Validation                            │
│                                                                          │
│  Health Checks:                                                         │
│  └─ Primary HTTPS (443)                                                 │
│  └─ Primary HTTP (80)                                                   │
│  └─ Multi-region Observers                                              │
└─────────────────────────────────────────────────────────────────────────┘
```

## Phase 1: Domain Registration Verification

### Step 1.1: Check Domain Registration Status

```bash
# Check if domain is registered in Route 53
aws route53domains list-domains --query "Domains[?DomainName=='josephwambugu.com']"

# Expected output should show the domain if registered
```

### Step 1.2: Transfer Domain to Route 53 (if needed)

If the domain is registered elsewhere, transfer it to Route 53:

```bash
# Initiate domain transfer
aws route53domains transfer-domain \
    --domain-name josephwambugu.com \
    --duration-in-years 1 \
    --admin-contact '{
        "FirstName": "Joseph",
        "LastName": "Wambugu",
        "OrganizationName": "Joseph Wambugu Portfolio",
        "AddressLine1": "123 Business Street",
        "City": "Nairobi",
        "State": "Nairobi",
        "CountryCode": "KE",
        "ZipCode": "00100",
        "PhoneNumber": "+254.123456789",
        "Email": "admin@josephwambugu.com"
    }' \
    --registrant-contact '{
        "FirstName": "Joseph",
        "LastName": "Wambugu",
        "OrganizationName": "Joseph Wambugu Portfolio",
        "AddressLine1": "123 Business Street",
        "City": "Nairobi",
        "State": "Nairobi",
        "CountryCode": "KE",
        "ZipCode": "00100",
        "PhoneNumber": "+254.123456789",
        "Email": "admin@josephwambugu.com"
    }' \
    --tech-contact '{
        "FirstName": "Joseph",
        "LastName": "Wambugu",
        "OrganizationName": "Joseph Wambugu Portfolio",
        "AddressLine1": "123 Business Street",
        "City": "Nairobi",
        "State": "Nairobi",
        "CountryCode": "KE",
        "ZipCode": "00100",
        "PhoneNumber": "+254.123456789",
        "Email": "admin@josephwambugu.com"
    }' \
    --nameservers '[
        {"Name":"ns-1234.awsdns-56.com"},
        {"Name":"ns-7890.awsdns-12.org"},
        {"Name":"ns-2345.awsdns-34.net"},
        {"Name":"ns-6789.awsdns-56.co.uk"}
    ]'

# Check transfer status
aws route53domains get-domain-detail --domain-name josephwambugu.com
```

### Step 1.3: Verify Domain Transfer

```bash
# Verify domain is active
aws route53domains list-domains --query "Domains[?DomainName=='josephwambugu.com'].DomainName"

# Check domain availability
aws route53domains check-domain-availability --domain-name josephwambugu.com
```

## Phase 2: Route 53 Hosted Zone Deployment

### Step 2.1: Deploy Terraform Configuration

```bash
# Navigate to terraform directory
cd .kiro/specs/aws-portfolio-architecture/terraform

# Initialize Terraform
terraform init \
    -backend=false \
    -var="primary_domain=josephwambugu.com" \
    -var="staging_domain=staging.josephwambugu.com" \
    -var="environment=production"

# Validate configuration
terraform validate

# Preview changes
terraform plan \
    -var="primary_domain=josephwambugu.com" \
    -var="staging_domain=staging.josephwambugu.com" \
    -var="environment=production"

# Apply configuration
terraform apply \
    -var="primary_domain=josephwambugu.com" \
    -var="staging_domain=staging.josephwambugu.com" \
    -var="environment=production" \
    -auto-approve
```

### Step 2.2: Verify Hosted Zone Creation

```bash
# Get primary hosted zone ID
PRIMARY_ZONE_ID=$(terraform output -raw primary_hosted_zone_id)
echo "Primary Hosted Zone ID: $PRIMARY_ZONE_ID"

# Get staging hosted zone ID
STAGING_ZONE_ID=$(terraform output -raw staging_hosted_zone_id)
echo "Staging Hosted Zone ID: $STAGING_ZONE_ID"

# Get name servers for primary domain
echo "Primary Name Servers:"
terraform output -raw primary_hosted_zone_name_servers

# Get name servers for staging domain
echo "Staging Name Servers:"
terraform output -raw staging_hosted_zone_name_servers
```

### Step 2.3: Update Domain Name Servers

Update the domain's name servers to point to the Route 53 hosted zone:

```bash
# Get current name servers
aws route53 get-hosted-zone --id $PRIMARY_ZONE_ID | jq -r '.DelegationSet.NameServers[]'

# Update domain name servers (if domain registered elsewhere)
aws route53domains update-domain-name-servers \
    --domain-name josephwambugu.com \
    --nameservers '[
        {"Name":"ns-1234.awsdns-56.com","GlueIp":""},
        {"Name":"ns-7890.awsdns-12.org","GlueIp":""},
        {"Name":"ns-2345.awsdns-34.net","GlueIp":""},
        {"Name":"ns-6789.awsdns-56.co.uk","GlueIp":""}
    ]'

# Verify name server update
aws route53domains get-domain-detail --domain-name josephwambugu.com | jq '.Nameservers'
```

## Phase 3: ACM Certificate Validation

### Step 3.1: Create ACM Certificates

```bash
# List ACM certificates
aws acm list-certificates --query "CertificateSummaryList[?DomainName=='josephwambugu.com']"

# Request certificate if not exists
aws acm request-certificate \
    --domain-name josephwambugu.com \
    --subject-alternative-names "*.josephwambugu.com,staging.josephwambugu.com,*.staging.josephwambugu.com" \
    --validation-method DNS \
    --options CertificateTransparencyLoggingPreference=ENABLED
```

### Step 3.2: Verify DNS Validation Records

```bash
# Get certificate ARN
CERTIFICATE_ARN=$(aws acm list-certificates --query "CertificateSummaryList[?DomainName=='josephwambugu.com'].CertificateArn" --output text)
echo "Certificate ARN: $CERTIFICATE_ARN"

# Describe certificate
aws acm describe-certificate --certificate-arn $CERTIFICATE_ARN

# Get domain validation options
aws acm describe-certificate --certificate-arn $CERTIFICATE_ARN | jq '.Certificate.DomainValidationOptions'

# Verify DNS records exist in Route 53
aws route53 list-resource-record-sets \
    --hosted-zone-id $PRIMARY_ZONE_ID \
    --query "ResourceRecordSets[?Type=='CNAME']"
```

### Step 3.3: Complete Certificate Validation

```bash
# Validate certificate (Terraform should handle this automatically)
aws acm request-certificate-validation \
    --certificate-arn $CERTIFICATE_ARN \
    --validation-records '[
        {
            "Name": "_abc123.josephwambugu.com",
            "Type": "CNAME",
            "Value": "_xyz789.acm-validations.aws"
        }
    ]'

# Verify certificate validation status
aws acm describe-certificate --certificate-arn $CERTIFICATE_ARN | jq '.Certificate.Status'
```

## Phase 4: CloudFront Distribution Configuration

### Step 4.1: Verify CloudFront Distribution

```bash
# Get CloudFront distribution ID
CLOUDFRONT_ID="YOUR_CLOUDFRONT_DISTRIBUTION_ID"

# Get distribution details
aws cloudfront get-distribution --id $CLOUDFRONT_ID | jq '.Distribution.Id'

# Get distribution domain name
aws cloudfront get-distribution --id $CLOUDFRONT_ID | jq '.Distribution.DomainName'
```

### Step 4.2: Update Route 53 Records

```bash
# Update primary A record
aws route53 change-resource-record-sets \
    --hosted-zone-id $PRIMARY_ZONE_ID \
    --change-batch '{
        "Changes": [{
            "Action": "UPSERT",
            "ResourceRecordSet": {
                "Name": "josephwambugu.com",
                "Type": "A",
                "AliasTarget": {
                    "HostedZoneId": "Z2FDTNDATAQYW2",
                    "DNSName": "YOUR_CLOUDFRONT_DOMAIN.cloudfront.net",
                    "EvaluateTargetHealth": false
                }
            }
        }]
    }'

# Update primary AAAA record
aws route53 change-resource-record-sets \
    --hosted-zone-id $PRIMARY_ZONE_ID \
    --change-batch '{
        "Changes": [{
            "Action": "UPSERT",
            "ResourceRecordSet": {
                "Name": "josephwambugu.com",
                "Type": "AAAA",
                "AliasTarget": {
                    "HostedZoneId": "Z2FDTNDATAQYW2",
                    "DNSName": "YOUR_CLOUDFRONT_DOMAIN.cloudfront.net",
                    "EvaluateTargetHealth": false
                }
            }
        }]
    }'
```

## Phase 5: Health Check Configuration

### Step 5.1: Verify Health Checks

```bash
# List health checks
aws route53 list-health-checks --query "HealthChecks[].{ID:Id,Name:Name,Status:HealthCheckConfig.Type}"

# Get health check status
HEALTH_CHECK_ID=$(aws route53 list-health-checks --query "HealthChecks[?Name=='josephwambugu.com-https-healthcheck'].Id" --output text)
aws route53 get-health-check-status --health-check-id $HEALTH_CHECK_ID
```

### Step 5.2: Test Health Checks

```bash
# Test HTTPS health check
curl -I -k https://josephwambugu.com

# Test HTTP health check
curl -I http://josephwambugu.com

# Verify from different locations
curl -I -k https://josephwambugu.com --resolve josephwambugu.com:443:1.1.1.1
curl -I -k https://josephwambugu.com --resolve josephwambugu.com:443:8.8.8.8
```

## Phase 6: DNS Propagation Verification

### Step 6.1: Global DNS Resolution Test

```bash
# Test primary domain
echo "Testing primary domain:"
dig +short josephwambugu.com @8.8.8.8
dig +short josephwambugu.com @1.1.1.1

# Test staging domain
echo "Testing staging domain:"
dig +short staging.josephwambugu.com @8.8.8.8
dig +short staging.josephwambugu.com @1.1.1.1

# Check name server resolution
echo "Checking NS records:"
nslookup -type=ns josephwambugu.com
```

### Step 6.2: DNS Propagation Monitoring

```bash
# Monitor DNS propagation
for ns in 8.8.8.8 1.1.1.1 9.9.9.9 208.67.222.222; do
    echo "Testing DNS resolver: $ns"
    dig +short josephwambugu.com @$ns
done

# Check Cloudflare DNS
dig +short josephwambugu.com @1.1.1.1
```

## Phase 7: Security and Monitoring

### Step 7.1: Configure CloudWatch Alarms

```bash
# Create CloudWatch alarm for health check failures
aws cloudwatch put-metric-alarm \
    --alarm-name "Route53-HealthCheck-Failure-Primary" \
    --alarm-description "Alarm when primary health check fails" \
    --metric-name HealthCheckStatus \
    --namespace AWS/Route53 \
    --statistic Average \
    --period 60 \
    --threshold 1 \
    --comparison-operator LessThanThreshold \
    --dimensions Name=healthcheck,Value=$HEALTH_CHECK_ID \
    --evaluation-periods 1 \
    --alarm-actions arn:aws:sns:us-east-1:123456789012:notifications

# Create CloudWatch alarm for latency
aws cloudwatch put-metric-alarm \
    --alarm-name "Route53-HealthCheck-Latency-Primary" \
    --alarm-description "Alarm when primary latency exceeds threshold" \
    --metric-name HealthyHostCount \
    --namespace AWS/Route53 \
    --statistic Average \
    --period 60 \
    --threshold 3 \
    --comparison-operator LessThanThreshold \
    --dimensions Name=healthcheck,Value=$HEALTH_CHECK_ID \
    --evaluation-periods 2 \
    --alarm-actions arn:aws:sns:us-east-1:123456789012:notifications
```

### Step 7.2: Enable Query Logging

```bash
# Create CloudWatch log group for DNS queries
aws logs create-log-group --log-group-name /aws/route53/dns-queries

# Create query logging configuration
QUERY_LOG_ID=$(aws route53 create-query-log \
    --name "primary-dns-query-logs" \
    --hosted-zone-id $PRIMARY_ZONE_ID \
    --cloudwatch-logs-log-arn "arn:aws:logs:us-east-1:123456789012:log-group:/aws/route53/dns-queries" \
    --query "QueryLog.Id" \
    --output text)

echo "Query Log ID: $QUERY_LOG_ID"
```

## Phase 8: Troubleshooting

### 8.1: DNS Propagation Issues

```bash
# Check domain availability
aws route53domains check-domain-availability --domain-name josephwambugu.com

# Verify domain transfer status
aws route53domains get-domain-detail --domain-name josephwambugu.com | jq '.TransferStatus'

# Check name server consistency
for ns in ns-1234.awsdns-56.com ns-7890.awsdns-12.org ns-2345.awsdns-34.net ns-6789.awsdns-56.co.uk; do
    echo "Checking $ns:"
    dig +short josephwambugu.com @$ns
done
```

### 8.2: ACM Certificate Issues

```bash
# Check certificate status
aws acm describe-certificate --certificate-arn $CERTIFICATE_ARN | jq '.Certificate'

# Request certificate re-validation
aws acm request-certificate-revalidation --certificate-arn $CERTIFICATE_ARN

# Check validation records
aws route53 list-resource-record-sets \
    --hosted-zone-id $PRIMARY_ZONE_ID \
    --query "ResourceRecordSets[?Type=='CNAME' || Type=='TXT']"
```

### 8.3: Health Check Issues

```bash
# Get health check details
aws route53 get-health-check --health-check-id $HEALTH_CHECK_ID | jq '.HealthCheck'

# Get health check failure reason
aws route53 get-health-check-last-failure-reason --health-check-id $HEALTH_CHECK_ID

# Check CloudWatch metrics
aws cloudwatch get-metric-statistics \
    --metric-name HealthCheckStatus \
    --namespace AWS/Route53 \
    --dimensions Name=healthcheck,Value=$HEALTH_CHECK_ID \
    --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%SZ) \
    --end-time $(date -u +%Y-%m-%dT%H:%M:%SZ) \
    --period 60 \
    --statistics Average
```

## Phase 9: Cost Optimization

### 9.1: Monitor Route 53 Costs

```bash
# Get Route 53 costs
aws ce get-cost-and-usage \
    --time-period Start=$(date -u -d '1 month ago' +%Y-%m-%d),End=$(date -u +%Y-%m-%d) \
    --granularity MONTHLY \
    --metrics UnblendedCost \
    --filter '{"Dimensions": {"Key": "SERVICE", "Values": ["Amazon Route 53"]}}'

# Get by hosted zone
aws ce get-cost-and-usage \
    --time-period Start=$(date -u -d '1 month ago' +%Y-%m-%d),End=$(date -u +%Y-%m-%d) \
    --granularity MONTHLY \
    --metrics UnblendedCost \
    --group-by Type=DIMENSION,Key=SERVICE \
    --filter '{"Dimensions": {"Key": "SERVICE", "Values": ["Amazon Route 53"]}}'
```

### 9.2: Cost Savings Recommendations

1. **Use Simple Routing**: Avoid complex routing policies unless needed
2. **Limit Health Checks**: Only create essential health checks
3. **Enable Query Logging**: Monitor DNS queries to optimize configuration
4. **Use Tagging**: Track costs by environment and purpose
5. **Consider Reserved Capacity**: For predictable traffic patterns

## Phase 10: Best Practices

### 10.1: DNS Security

- Enable DNSSEC for domain security
- Use private hosted zones for internal DNS
- Implement Route 53 Resolver for hybrid DNS
- Monitor DNS queries for anomalies

### 10.2: Monitoring and Alerting

- Set up CloudWatch alarms for health check failures
- Monitor DNS query logs for suspicious activity
- Implement latency-based alerting
- Create dashboards for DNS metrics

### 10.3: Backup and Recovery

- Export hosted zone configurations
- Maintain DNS documentation
- Test failover procedures
- Implement DNS backup solutions

## Summary

This deployment guide covers:

1. Domain registration verification and transfer
2. Route 53 hosted zone creation via Terraform
3. ACM certificate validation
4. CloudFront distribution configuration
5. Health check setup and monitoring
6. DNS propagation verification
7. Security and monitoring configuration
8. Troubleshooting common issues
9. Cost optimization strategies
10. Best practices for DNS management

For questions or issues, refer to the AWS Route 53 documentation or contact the DevOps team.