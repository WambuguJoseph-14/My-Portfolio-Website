# Route 53 DNS Verification and Troubleshooting Guide

## Overview

This guide provides comprehensive verification procedures and troubleshooting steps for Route 53 DNS configuration with Amplify distribution.

## Verification Procedures

### 1. DNS Record Verification

#### 1.1 Verify Primary Domain Records

```bash
# Check A record
dig +short A josephwambugu.com @8.8.8.8

# Expected output should show CloudFront/Amplify distribution domain
# Example: d1234567890abc.cloudfront.net

# Check AAAA record (IPv6)
dig +short AAAA josephwambugu.com @8.8.8.8

# Check NS records
dig +short NS josephwambugu.com

# Check CNAME records for subdomains
dig +short CNAME www.josephwambugu.com
dig +short CNAME blog.josephwambugu.com

# Verify TXT records
dig +short TXT josephwambugu.com

# Check SPF record
dig +short TXT josephwambugu.com | grep "v=spf1"
```

#### 1.2 Verify Staging Domain Records

```bash
# Check staging A record
dig +short A staging.josephwambugu.com @8.8.8.8

# Check staging CNAME for subdomains
dig +short CNAME www.staging.josephwambugu.com
```

#### 1.3 Verify ACM Certificate Validation Records

```bash
# Check CNAME records for ACM validation
dig +short CNAME _abc123.josephwambugu.com

# Expected format: _xyz789.acm-validations.aws
```

### 2. DNS Propagation Verification

#### 2.1 Global DNS Resolution Test

```bash
# Test with multiple DNS resolvers
for resolver in 8.8.8.8 1.1.1.1 9.9.9.9 208.67.222.222; do
  echo "Testing resolver: $resolver"
  dig +short A josephwambugu.com @$resolver
done

# Check from different locations
echo "=== Google DNS (8.8.8.8) ==="
dig +short A josephwambugu.com @8.8.8.8

echo "=== Cloudflare DNS (1.1.1.1) ==="
dig +short A josephwambugu.com @1.1.1.1

echo "=== Quad9 DNS (9.9.9.9) ==="
dig +short A josephwambugu.com @9.9.9.9
```

#### 2.2 DNS Propagation Timeline

DNS propagation typically takes:

- **Initial Update**: Immediate (Record updated in Route 53)
- **TTL-based Propagation**: 5-30 minutes (based on TTL settings)
- **Global Propagation**: 5-60 minutes (varies by location)
- **Full Propagation**: Up to 2 hours (worldwide)

Monitor propagation:

```bash
# Check DNS propagation status
for i in {1..12}; do
  echo "Check $i: $(date)"
  dig +short A josephwambugu.com @8.8.8.8
  sleep 300  # Wait 5 minutes
done
```

### 3. Health Check Verification

#### 3.1 Verify Health Check Configuration

```bash
# List health checks
aws route53 list-health-checks --query "HealthChecks[].{ID:Id,Name:Name,Status:HealthCheckStatus}"

# Get health check status
aws route53 get-health-check-status --health-check-id YOUR_HEALTH_CHECK_ID

# Get health check last failure reason
aws route53 get-health-check-last-failure-reason --health-check-id YOUR_HEALTH_CHECK_ID
```

#### 3.2 Test Health Check Endpoints

```bash
# Test HTTPS endpoint
curl -I -k https://josephwambugu.com

# Test HTTP redirect
curl -I http://josephwambugu.com

# Test from different regions
curl -I -k https://josephwambugu.com --resolve josephwambugu.com:443:1.1.1.1
```

### 4. Amplify Integration Verification

#### 4.1 Verify Amplify App Configuration

```bash
# List Amplify apps
aws amplify list-apps --query "apps[?name=='josephwambugu.com-app']"

# Get app details
aws amplify get-app --app-id YOUR_AMPLIFY_APP_ID

# Check deployment status
aws amplify list-commits --app-id YOUR_AMPLIFY_APP_ID
```

#### 4.2 Verify Custom Domain Mapping

```bash
# Check Amplify custom domains
aws amplify list-domains --app-id YOUR_AMPLIFY_APP_ID

# Verify domain verification
aws acm list-certificates --query "CertificateSummaryList[?DomainName=='josephwambugu.com']"
```

## Troubleshooting Guide

### 1. DNS Resolution Issues

#### Issue: Domain not resolving

**Symptoms**:
- `dig +short josephwambugu.com` returns empty or timeout
- Browser shows "Server not found"

**Troubleshooting Steps**:

```bash
# 1. Check if domain is registered
aws route53domains list-domains --query "Domains[?DomainName=='josephwambugu.com']"

# 2. Verify hosted zone exists
aws route53 list-hosted-zones-by-name --dns-name josephwambugu.com

# 3. Check name servers are correctly configured
aws route53 get-hosted-zone --id HOSTED_ZONE_ID

# 4. Verify domain name servers at registrar
dig NS josephwambugu.com

# 5. Check Route 53 records
aws route53 list-resource-record-sets --hosted-zone-id HOSTED_ZONE_ID
```

#### Issue: DNS propagation incomplete

**Symptoms**:
- Some locations can access site, others cannot
- Inconsistent DNS resolution across resolvers

**Troubleshooting Steps**:

```bash
# 1. Check DNS TTL
dig +short TTL josephwambugu.com

# 2. Clear local DNS cache
# Windows: ipconfig /flushdns
# macOS: sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder
# Linux: sudo systemd-resolve --flush-caches

# 3. Wait for TTL to expire or reduce TTL
# Current TTL should be at least 60 seconds for quick propagation
```

### 2. Health Check Failures

#### Issue: Health check failing

**Symptoms**:
- CloudWatch alarms triggering
- Health check status showing unhealthy

**Troubleshooting Steps**:

```bash
# 1. Get health check details
aws route53 get-health-check --health-check-id HEALTH_CHECK_ID

# 2. Check failure reason
aws route53 get-health-check-last-failure-reason --health-check-id HEALTH_CHECK_ID

# 3. Test endpoint directly
curl -v https://josephwambugu.com

# 4. Check CloudWatch metrics
aws cloudwatch get-metric-statistics \
  --metric-name HealthCheckStatus \
  --namespace AWS/Route53 \
  --dimensions Name=healthcheck,Value=HEALTH_CHECK_ID \
  --start-time $(date -u -d '1 hour ago' +%Y-%m-%dT%H:%M:%SZ) \
  --end-time $(date -u +%Y-%m-%dT%H:%M:%SZ) \
  --period 60 \
  --statistics Average
```

#### Issue: HTTPS health check timeout

**Possible Causes**:
- SSL/TLS certificate not configured correctly
- Security groups blocking port 443
- Amplify distribution not configured

**Solutions**:

```bash
# 1. Verify SSL certificate
aws acm describe-certificate --certificate-arn CERTIFICATE_ARN

# 2. Check security groups
aws ec2 describe-security-groups --group-names amplify-sg

# 3. Test SSL connection
openssl s_client -connect josephwambugu.com:443

# 4. Verify CloudFront distribution
aws cloudfront get-distribution --id DISTRIBUTION_ID
```

### 3. ACM Certificate Validation Issues

#### Issue: Certificate validation failed

**Symptoms**:
- Certificate status showing FAILED or PENDING_VALIDATION
- HTTPS not working

**Troubleshooting Steps**:

```bash
# 1. Check certificate status
aws acm describe-certificate --certificate-arn CERTIFICATE_ARN

# 2. Verify DNS validation records
aws route53 list-resource-record-sets \
  --hosted-zone-id HOSTED_ZONE_ID \
  --query "ResourceRecordSets[?Type=='CNAME']"

# 3. Request certificate revalidation
aws acm request-certificate-revalidation \
  --certificate-arn CERTIFICATE_ARN

# 4. Check certificate domain validation options
aws acm list-certificates --query "CertificateSummaryList[].{Domain:DomainName,Status:Status}"
```

### 4. Amplify Deployment Issues

#### Issue: Amplify app not deploying

**Symptoms**:
- Deployment stuck in PROGRESSING
- Build fails with errors

**Troubleshooting Steps**:

```bash
# 1. Check Amplify app status
aws amplify get-app --app-id APP_ID

# 2. List commits
aws amplify list-commits --app-id APP_ID

# 3. Check build logs
aws amplify get-job --app-id APP_ID --job-id JOB_ID

# 4. Verify GitHub integration
aws amplify get-app --app-id APP_ID | jq '.app.repository'
```

#### Issue: Custom domain not mapped

**Symptoms**:
- Custom domain showing as "pending verification"
- DNS records not being created

**Troubleshooting Steps**:

```bash
# 1. Check Amplify domains
aws amplify list-domains --app-id APP_ID

# 2. Verify hosted zone permissions
aws route53 list-hosted-zones-by-name --dns-name josephwambugu.com

# 3. Check IAM permissions
aws iam get-role-policy --role-name ROLE_NAME --policy-name POLICY_NAME
```

### 5. SSL/TLS Issues

#### Issue: SSL certificate not working

**Symptoms**:
- Browser showing "Not Secure" warning
- SSL handshake failures

**Troubleshooting Steps**:

```bash
# 1. Check certificate validity
openssl s_client -connect josephwambugu.com:443 -servername josephwambugu.com

# 2. Verify certificate chain
curl -v https://josephwambugu.com 2>&1 | grep -A 10 "SSL certificate verify"

# 3. Check Amplify domain mapping
aws amplify list-domain-associations --app-id APP_ID

# 4. Verify ACM certificate status
aws acm describe-certificate --certificate-arn CERTIFICATE_ARN | jq '.Certificate.Status'
```

## DNS Configuration Checklist

### Pre-Deployment

- [ ] Domain registered and transferred to Route 53
- [ ] Hosted zones created for primary and staging domains
- [ ] Name servers configured at domain registrar
- [ ] ACM certificates requested with DNS validation
- [ ] Amplify app created and connected to GitHub
- [ ] IAM roles created with least-privilege permissions

### Deployment

- [ ] Route 53 A records created for primary domain
- [ ] Route 53 AAAA records created for IPv6
- [ ] CNAME records created for subdomains
- [ ] ACM validation CNAME records created
- [ ] Health checks configured
- [ ] Query logging enabled

### Post-Deployment

- [ ] DNS propagation verified globally
- [ ] HTTPS endpoints accessible
- [ ] HTTP to HTTPS redirect working
- [ ] Health checks showing healthy status
- [ ] CloudWatch alarms configured and tested
- [ ] SSL certificate validated

## Monitoring and Alerting

### CloudWatch Alarms to Create

1. **Route53-Primary-HTTPS-Failure**
   - Metric: HealthCheckStatus
   - Threshold: < 1
   - Duration: 1 period
   - Action: SNS notification

2. **Route53-Primary-Latency-High**
   - Metric: Latency
   - Threshold: > 200ms
   - Duration: 2 periods
   - Action: SNS notification

3. **Route53-DNS-Query-Volume**
   - Metric: QueryCount
   - Threshold: > 100000
   - Duration: 1 hour
   - Action: SNS notification

## Performance Optimization

### DNS Optimization Tips

1. **Use Route 53 latency-based routing** for global users
2. **Configure health checks** for automatic failover
3. **Enable query logging** for DNS analytics
4. **Use weighted routing** for canary deployments
5. **Monitor TTL values** for faster propagation

### Cost Optimization

1. **Enable query logging** only for critical domains
2. **Use simple routing** unless complex policies needed
3. **Limit health checks** to essential endpoints
4. **Use tags** for cost allocation and tracking

## Support and Resources

- [AWS Route 53 Documentation](https://docs.aws.amazon.com/route53/)
- [AWS Amplify Documentation](https://docs.aws.amazon.com/amplify/)
- [AWS ACM Documentation](https://docs.aws.amazon.com/acm/)
- [AWS Health Checks Documentation](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/dns-configuring-health-checks.html)