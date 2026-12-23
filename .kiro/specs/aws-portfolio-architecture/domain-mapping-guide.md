# Custom Domain Mapping Guide for Joseph Wambugu Portfolio

## Overview

This guide provides step-by-step instructions for setting up custom domain mapping with ACM certificates for the Joseph Wambugu Portfolio website.

## Domains Configured

- **Primary Domain**: josephwambugu.com (production)
- **Staging Domain**: staging.josephwambugu.com (staging)
- **WWW Domain**: www.josephwambugu.com (redirect to primary)

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                              USER TRAFFIC                                             │
│                                 (HTTP/HTTPS)                                          │
└─────────────────────────────────────────────────────────────────────────────────────┘
                                             │
                                             ▼
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                    Route 53 (DNS)                                                    │
│  ┌───────────────────────────────────────────────────────────────────────────────┐  │
│  │  Primary Zone: josephwambugu.com                                               │  │
│  │  • A/AAAA Records → Amplify Distribution                                       │  │
│  │  • CNAME Records for www → primary domain                                      │  │
│  │  • ACM Validation Records                                                       │  │
│  │  • Health Checks                                                                │  │
│  └───────────────────────────────────────────────────────────────────────────────┘  │
│  ┌───────────────────────────────────────────────────────────────────────────────┐  │
│  │  Staging Zone: staging.josephwambugu.com                                       │  │
│  │  • A/AAAA Records → Amplify Distribution                                       │  │
│  │  • ACM Validation Records                                                       │  │
│  └───────────────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────────────┘
                                             │
                                             ▼
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                    AWS ACM (Certificates)                                             │
│  • josephwambugu.com Certificate                                                    │
│  • staging.josephwambugu.com Certificate                                            │
│  • www.josephwambugu.com Certificate                                                │
│  • SAN Certificates for subdomains                                                  │
│  • Auto-renewal Enabled                                                             │
└─────────────────────────────────────────────────────────────────────────────────────┘
                                             │
                                             ▼
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                    AWS Amplify Hosting                                                │
│  ┌───────────────────────────────────────────────────────────────────────────────┐  │
│  │  Primary App: josephwambugu.com-app                                             │  │
│  │  • Branch: main (production)                                                   │  │
│  │  • Custom Domain: josephwambugu.com                                            │  │
│  │  • SSL Certificate: ACM                                                        │  │
│  │  • Auto-subdomains: staging.*, preview.*                                       │  │
│  └───────────────────────────────────────────────────────────────────────────────┘  │
│  ┌───────────────────────────────────────────────────────────────────────────────┐  │
│  │  Staging App: staging.josephwambugu.com-app                                    │  │
│  │  • Branch: staging (staging)                                                   │  │
│  │  • Custom Domain: staging.josephwambugu.com                                    │  │
│  │  • SSL Certificate: ACM                                                        │  │
│  └───────────────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────────────┘
                                             │
                                             ▼
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                    GitHub Repository                                                  │
│  Repository: WambuguJoseph-14/My-Portfolio-Website                                   │
│  Branches: main (production), staging (staging)                                      │
│  Webhook: Auto-deploy on push                                                        │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

## Prerequisites

### 1. Route 53 Hosted Zones

Create two Route 53 hosted zones:

**Primary Hosted Zone (josephwambugu.com)**
- Domain: josephwambugu.com
- Type: Public hosted zone

**Staging Hosted Zone (staging.josephwambugu.com)**
- Domain: staging.josephwambugu.com
- Type: Public hosted zone

### 2. IAM Permissions

Ensure you have the following IAM permissions:

- `acm:RequestCertificate`
- `acm:DescribeCertificate`
- `acm:GetCertificate`
- `route53:ChangeResourceRecordSets`
- `route53:GetChange`
- `route53:GetHostedZone`
- `amplify:CreateDomainAssociation`
- `amplify:GetApp`
- `iam:PassRole`

## Implementation Steps

### Step 1: Configure ACM Certificates

#### Option A: Using AWS Console

1. **Navigate to ACM Console**
   - Go to [AWS Certificate Manager](https://console.aws.amazon.com/acm/home)

2. **Request Certificate for Primary Domain**
   - Click "Request certificate"
   - Enter domain: `josephwambugu.com`
   - Add subject alternative names:
     - `www.josephwambugu.com`
     - `*.josephwambugu.com`
   - Choose validation method: DNS
   - Click "Request"

3. **Request Certificate for Staging Domain**
   - Click "Request certificate"
   - Enter domain: `staging.josephwambugu.com`
   - Add subject alternative name: `*.staging.josephwambugu.com`
   - Choose validation method: DNS
   - Click "Request"

#### Option B: Using Terraform

```bash
cd terraform
terraform init
terraform plan -var="enable_acm_certificates=true"
terraform apply -var="enable_acm_certificates=true"
```

### Step 2: Validate ACM Certificates

#### DNS Validation

1. **Get Validation Records from ACM**

For primary domain:
```bash
aws acm describe-certificate \
  --certificate-arn arn:aws:acm:us-east-1:{ACCOUNT_ID}:certificate/{CERTIFICATE_ID} \
  --query "Certificate.DomainValidationOptions"
```

For staging domain:
```bash
aws acm describe-certificate \
  --certificate-arn arn:aws:acm:us-east-1:{ACCOUNT_ID}:certificate/{CERTIFICATE_ID} \
  --query "Certificate.DomainValidationOptions"
```

2. **Create DNS Validation Records in Route 53**

For each validation record, create a DNS record in the appropriate hosted zone.

Example for primary domain:
```json
{
  "Name": "_abc123.josephwambugu.com",
  "Type": "CNAME",
  "TTL": 60,
  "ResourceRecords": [{"Value": "_def456.acm-validations.aws"}]
}
```

#### Option A: Using AWS Console

1. Navigate to Route 53 Hosted Zones
2. Select the appropriate hosted zone
3. Click "Create Record"
4. Enter the validation record details from ACM
5. Save the record

#### Option B: Using AWS CLI

```bash
aws route53 change-resource-record-sets \
  --hosted-zone-id {HOSTED_ZONE_ID} \
  --change-batch '{
    "Changes": [{
      "Action": "CREATE",
      "ResourceRecordSet": {
        "Name": "_abc123.josephwambugu.com",
        "Type": "CNAME",
        "TTL": 60,
        "ResourceRecords": [{"Value": "_def456.acm-validations.aws"}]
      }
    }]
  }'
```

#### Option C: Using Terraform

Terraform automatically creates the validation records when `enable_acm_certificates` is set to `true`.

### Step 3: Configure Amplify Domain Associations

#### Option A: Using AWS Console

1. **Navigate to Amplify Console**
   - Go to [AWS Amplify Console](https://console.aws.amazon.com/amplify/home)

2. **Associate Custom Domain with Primary App**
   - Select your Amplify app (josephwambugu.com-app)
   - Click "Domain management"
   - Click "Connect domain"
   - Enter domain: `josephwambugu.com`
   - Select the ACM certificate
   - Enable auto-subdomain creation
   - Add subdomains:
     - Branch: staging, Prefix: staging
   - Click "Save"

3. **Associate Custom Domain with Staging App**
   - Select your staging Amplify app
   - Click "Domain management"
   - Click "Connect domain"
   - Enter domain: `staging.josephwambugu.com`
   - Select the ACM certificate
   - Click "Save"

#### Option B: Using AWS CLI

```bash
# Primary domain association
aws amplify create-domain-association \
  --app-id {APP_ID} \
  --domain-name josephwambugu.com \
  --enable-auto-sub-domain \
  --auto-sub-domain-creation-patterns "staging" "preview-*" \
  --sub-domain-settings '[{
    "branchName": "main",
    "prefix": ""
  }, {
    "branchName": "staging",
    "prefix": "staging"
  }]'

# Staging domain association
aws amplify create-domain-association \
  --app-id {STAGING_APP_ID} \
  --domain-name staging.josephwambugu.com \
  --enable-auto-sub-domain \
  --auto-sub-domain-creation-patterns "staging-*" "preview-*" \
  --sub-domain-settings '[{
    "branchName": "staging",
    "prefix": ""
  }]'
```

#### Option C: Using Terraform

Terraform automatically creates domain associations when `enable_domain_association` is set to `true`.

### Step 4: Configure Route 53 DNS Records

#### A. Create A Records for Custom Domains

**Primary Domain (josephwambugu.com)**
```bash
aws route53 change-resource-record-sets \
  --hosted-zone-id {PRIMARY_HOSTED_ZONE_ID} \
  --change-batch '{
    "Changes": [{
      "Action": "CREATE",
      "ResourceRecordSet": {
        "Name": "josephwambugu.com",
        "Type": "A",
        "AliasTarget": {
          "HostedZoneId": "{AMPLIFY_HOSTED_ZONE_ID}",
          "DNSName": "{AMPLIFY_DISTRIBUTION_DOMAIN}",
          "EvaluateTargetHealth": false
        }
      }
    }]
  }'
```

**Staging Domain (staging.josephwambugu.com)**
```bash
aws route53 change-resource-record-sets \
  --hosted-zone-id {STAGING_HOSTED_ZONE_ID} \
  --change-batch '{
    "Changes": [{
      "Action": "CREATE",
      "ResourceRecordSet": {
        "Name": "staging.josephwambugu.com",
        "Type": "A",
        "AliasTarget": {
          "HostedZoneId": "{AMPLIFY_HOSTED_ZONE_ID}",
          "DNSName": "{AMPLIFY_DISTRIBUTION_DOMAIN}",
          "EvaluateTargetHealth": false
        }
      }
    }]
  }'
```

**WWW Domain (www.josephwambugu.com)**
```bash
aws route53 change-resource-record-sets \
  --hosted-zone-id {PRIMARY_HOSTED_ZONE_ID} \
  --change-batch '{
    "Changes": [{
      "Action": "CREATE",
      "ResourceRecordSet": {
        "Name": "www.josephwambugu.com",
        "Type": "CNAME",
        "TTL": 300,
        "ResourceRecords": [{"Value": "josephwambugu.com"}]
      }
    }]
  }'
```

#### B. Verify DNS Configuration

Test DNS resolution:
```bash
# Test primary domain
dig +short josephwambugu.com
nslookup josephwambugu.com

# Test staging domain
dig +short staging.josephwambugu.com
nslookup staging.josephwambugu.com

# Test www domain
dig +short www.josephwambugu.com
nslookup www.josephwambugu.com
```

### Step 5: Configure SSL Redirect

#### Option A: Using Amplify Console

1. **Navigate to Amplify Console**
   - Go to your Amplify app

2. **Configure redirects**
   - Click "Domain management"
   - Click "Redirects"
   - Add redirect rules:
     - Source: `http://josephwambugu.com/*`
     - Target: `https://josephwambugu.com/$1`
     - Type: 301 (Permanent)
     - Enable SSL redirect

#### Option B: Using Amplify Configuration

Update `amplify.yml` in your repository:

```yaml
version: 1
frontend:
  phases:
    preBuild:
      commands:
        - npm ci
    build:
      commands:
        - npm run build
  artifacts:
    baseDirectory: dist
    files:
      - '**/*'
  customHeaders:
    - pattern: '**/*'
      headers:
        - key: 'Strict-Transport-Security'
          value: 'max-age=31536000; includeSubDomains'
        - key: 'X-Frame-Options'
          value: 'DENY'
        - key: 'X-Content-Type-Options'
          value: 'nosniff'
        - key: 'X-XSS-Protection'
          value: '1; mode=block'
        - key: 'Content-Security-Policy'
          value: "default-src 'self' https://josephwambugu.com"
  redirects:
    - source: 'http://josephwambugu.com/<*>'
      target: 'https://josephwambugu.com/<*>'
      status: '301'
    - source: 'http://www.josephwambugu.com/<*>'
      target: 'https://josephwambugu.com/<*>'
      status: '301'
    - source: 'https://www.josephwambugu.com/<*>'
      target: 'https://josephwambugu.com/<*>'
      status: '301'
    - source: '</^[^.]+$|\\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|ttf)$)/^/.+>'
      target: '/index.html'
      status: '200'
  rewrites:
    - source: '</^[^.]+$|\\.(?!(css|gif|ico|jpg|js|png|txt|svg|woff|ttf)$)/^/.+>'
      target: '/index.html'
      status: '200'
```

## Verification Checklist

### ACM Certificates
- [ ] Primary certificate issued for josephwambugu.com
- [ ] Staging certificate issued for staging.josephwambugu.com
- [ ] WWW certificate issued for www.josephwambugu.com (if created separately)
- [ ] Certificate validation status shows "Issued"
- [ ] Certificate expiry date is within expected timeframe (365 days)

### Domain Associations
- [ ] Primary domain associated with Amplify app
- [ ] Staging domain associated with Amplify app
- [ ] Auto-subdomain creation enabled
- [ ] Custom subdomains configured

### DNS Records
- [ ] Primary A record pointing to Amplify
- [ ] Primary AAAA record (IPv6) pointing to Amplify
- [ ] Staging A record pointing to Amplify
- [ ] Staging AAAA record (IPv6) pointing to Amplify
- [ ] WWW CNAME pointing to primary domain
- [ ] ACM validation records created
- [ ] DNS propagation complete (check with dig/nslookup)

### SSL/TLS
- [ ] HTTPS access works for primary domain
- [ ] HTTPS access works for staging domain
- [ ] HTTP to HTTPS redirect works
- [ ] WWW to non-www redirect works
- [ ] SSL certificate valid and not expired

### Amplify Configuration
- [ ] Branch deployments working
- [ ] Pull request previews enabled
- [ ] Environment variables configured
- [ ] Build settings correct

## Monitoring and Maintenance

### Certificate Renewal

ACM certificates auto-renew, but monitor expiration:

```bash
# Check certificate expiration
aws acm list-certificates --query "CertificateSummaryList[?DomainName=='josephwambugu.com'].{Domain:DomainName, Status:Status, Expiry:NotAfter}"
```

### DNS Health Checks

Configure Route 53 health checks:

```bash
# Create HTTPS health check
aws route53 create-health-check \
  --caller-reference "josephwambugu-https-check" \
  --health-check-config '{
    "FullyQualifiedDomainName": "josephwambugu.com",
    "Port": 443,
    "Type": "HTTPS",
    "ResourcePath": "/",
    "FailureThreshold": 3,
    "RequestInterval": 30,
    "EnableSNI": true
  }'
```

### CloudWatch Alarms

Set up alarms for certificate expiration and domain issues:

```bash
# Certificate expiration alarm
aws cloudwatch put-metric-alarm \
  --alarm-name "ACM-Certificate-Expiration-Warning" \
  --alarm-description "Alert when certificate expires within 30 days" \
  --metric-name "DaysToExpiry" \
  --namespace "AWS/ACM" \
  --statistic "Minimum" \
  --period 86400 \
  --threshold 30 \
  --comparison-operator "LessThanThreshold" \
  --alarm-actions "arn:aws:sns:us-east-1:{ACCOUNT_ID}:{SNS_TOPIC}"
```

## Troubleshooting

### Certificate Validation Issues

**Problem**: Certificate stuck in "Pending validation" state

**Solutions**:
1. Verify DNS validation records exist in Route 53
2. Check record names match exactly (including underscores)
3. Wait for DNS propagation (up to 30 minutes)
4. Use AWS CLI to request validation records again

### Domain Association Issues

**Problem**: Domain association fails

**Solutions**:
1. Verify ACM certificate is issued (not pending)
2. Check IAM permissions for domain association
3. Ensure hosted zone exists for domain
4. Verify Amplify app is active

### DNS Propagation Issues

**Problem**: DNS changes not propagating

**Solutions**:
1. Wait for TTL to expire (default 300 seconds)
2. Clear local DNS cache
3. Use `dig` to check name server responses
4. Check Route 53 hosted zone configuration

## Cost Considerations

### ACM
- Basic certificates: Free
- Advanced certificates: Additional cost

### Route 53
- Hosted zone: $0.50/month per hosted zone
- Query logging: Additional cost

### Amplify
- Hosting: ~$10-20/month
- Domain association: Free

### Estimated Total
- ACM: $0 (basic certificates)
- Route 53: $1.00/month (2 hosted zones)
- Amplify: $10-20/month
- **Total**: ~$11-21/month

## Next Steps

After completing domain mapping:

1. **Configure WAF** for web application protection
2. **Set up CloudFront** for advanced caching
3. **Configure CloudWatch** for monitoring
4. **Implement SSL/TLS best practices**
5. **Test all domains and subdomains**

## Support

For issues:
1. Check AWS CloudWatch logs
2. Review Amplify deployment logs
3. Verify Route 53 health checks
4. Contact AWS Support