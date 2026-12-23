# Task 4.3 Summary: Set Up Custom Domain Mapping

**Task**: Set up custom domain mapping for AWS Amplify with ACM SSL certificates  
**Domains**: josephwambugu.com (primary), staging.josephwambugu.com (staging)  
**Status**: ✅ Completed

## Overview

This task implements comprehensive custom domain mapping for the Joseph Wambugu Portfolio website, including ACM certificates, domain associations, DNS configuration, and IAM policies.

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
│                    IAM (Policies)                                                     │
│  • ACM Certificate Permissions                                                      │
│  • Route 53 DNS Validation Permissions                                              │
│  • Amplify Domain Association Permissions                                           │
│  • SSL Redirect Permissions                                                         │
└─────────────────────────────────────────────────────────────────────────────────────┘
```

## Deliverables

### 1. ACM Certificates Configuration ✅

**Files Created**:
- `.kiro/specs/aws-portfolio-architecture/terraform/acm-certificates.tf` - ACM certificates
- `.kiro/specs/aws-portfolio-architecture/domain-mapping-guide.md` - Domain mapping guide

**Features**:
- Primary certificate for josephwambugu.com
- Staging certificate for staging.josephwambugu.com
- WWW certificate for www.josephwambugu.com
- SAN certificates for subdomains
- DNS validation records in Route 53
- Auto-renewal enabled
- Certificate transparency logging

**Certificates Created**:
- `aws_acm_certificate.primary` - josephwambugu.com (with SANs)
- `aws_acm_certificate.staging` - staging.josephwambugu.com (with SANs)
- `aws_acm_certificate.www` - www.josephwambugu.com (optional)

### 2. Domain Associations for Amplify ✅

**Files Created**:
- `.kiro/specs/aws-portfolio-architecture/terraform/domain-mapping.tf` - Domain mapping

**Features**:
- Primary domain association with Amplify
- Staging domain association with Amplify
- Auto-subdomain creation
- Custom subdomain configuration
- SSL redirect configuration

**Domain Associations**:
- `aws_amplify_domain_association.primary` - Primary domain
- `aws_amplify_domain_association.staging` - Staging domain

### 3. IAM Policies for Domain Management ✅

**Files Created**:
- `.kiro/specs/aws-portfolio-architecture/terraform/iam-domain-management.tf` - IAM policies

**Features**:
- ACM certificate management permissions
- Route 53 DNS validation permissions
- Amplify domain association permissions
- SSL redirect permissions
- GitHub Actions OIDC support

**IAM Policies Created**:
- `aws_iam_policy.acm_certificates` - ACM permissions
- `aws_iam_policy.route53_dns_validation` - DNS validation permissions
- `aws_iam_policy.amplify_domain_association` - Amplify permissions
- `aws_iam_policy.ssl_redirect` - SSL redirect permissions
- `aws_iam_role.domain_management` - Combined role
- `aws_iam_role.github_domain_management` - GitHub OIDC role

### 4. Terraform Configuration ✅

**Files Updated**:
- `.kiro/specs/aws-portfolio-architecture/terraform/main.tf` - Main configuration
- `.kiro/specs/aws-portfolio-architecture/terraform/outputs.tf` - Outputs

**Features**:
- Amplify app configuration
- Branch configuration
- GitHub OIDC integration
- Domain mapping configuration
- Comprehensive outputs

### 5. Documentation ✅

**Files Created**:
- `.kiro/specs/aws-portfolio-architecture/domain-mapping-guide.md` - Domain mapping guide
- `.kiro/specs/aws-portfolio-architecture/terraform/DOMAIN_MAPPING.md` - Terraform domain mapping guide
- `.kiro/specs/aws-portfolio-architecture/terraform/README.md` - Terraform README

**Features**:
- Step-by-step domain mapping guide
- AWS console instructions
- Terraform usage guide
- Verification procedures
- Troubleshooting guide

### 6. Verification Scripts ✅

**Files Created**:
- `.kiro/specs/aws-portfolio-architecture/terraform/verify-domain-mapping.sh` - Bash verification
- `.kiro/specs/aws-portfolio-architecture/terraform/verify-domain-mapping.ps1` - PowerShell verification

**Features**:
- ACM certificate verification
- Amplify app verification
- Route 53 hosted zone verification
- DNS resolution testing
- HTTPS access testing
- Summary report

## Configuration Options

### Variable Configuration

**Domain Settings**:
- `primary_domain` - Primary domain (default: josephwambugu.com)
- `staging_domain` - Staging domain (default: staging.josephwambugu.com)
- `www_domain` - WWW subdomain (default: www.josephwambugu.com)

**Feature Flags**:
- `enable_acm_certificates` - Enable ACM certificates (default: true)
- `enable_domain_association` - Enable domain associations (default: true)
- `enable_ssl_redirect` - Enable SSL redirect (default: true)
- `enable_www_redirect` - Enable www redirect (default: true)

**Route 53 Settings**:
- `hosted_zone_id` - Primary hosted zone ID (optional)
- `staging_hosted_zone_id` - Staging hosted zone ID (optional)

## Implementation Steps

### Step 1: Configure ACM Certificates

**Option A: Using AWS Console**
1. Navigate to ACM Console
2. Request certificate for josephwambugu.com
3. Add SANs: www.josephwambugu.com, *.josephwambugu.com
4. Choose DNS validation
5. Repeat for staging domain

**Option B: Using Terraform**
```bash
cd terraform
terraform init
terraform plan -var="enable_acm_certificates=true"
terraform apply -var="enable_acm_certificates=true"
```

### Step 2: Validate ACM Certificates

**DNS Validation**:
1. Get validation records from ACM
2. Create DNS records in Route 53
3. Wait for validation (up to 30 minutes)

**Using Terraform**:
- Terraform automatically creates validation records
- Certificate validation happens automatically

### Step 3: Configure Domain Associations

**Option A: Using AWS Console**
1. Navigate to Amplify Console
2. Associate custom domain with primary app
3. Associate custom domain with staging app
4. Configure auto-subdomain creation

**Option B: Using Terraform**
```bash
terraform plan -var="enable_domain_association=true"
terraform apply -var="enable_domain_association=true"
```

### Step 4: Configure Route 53 DNS Records

**Option A: Using AWS Console**
1. Navigate to Route 53 Hosted Zones
2. Create A records for custom domains
3. Create CNAME records for www redirect
4. Verify DNS propagation

**Option B: Using Terraform**
- Terraform automatically creates DNS records
- Verify with `terraform output`

### Step 5: Verify Configuration

**Using Bash Script**:
```bash
cd terraform
./verify-domain-mapping.sh
```

**Using PowerShell Script**:
```bash
cd terraform
.\verify-domain-mapping.ps1
```

## Verification Checklist

### ACM Certificates
- [ ] Primary certificate issued for josephwambugu.com
- [ ] Staging certificate issued for staging.josephwambugu.com
- [ ] WWW certificate issued for www.josephwambugu.com
- [ ] Certificate validation status shows "Issued"
- [ ] Certificate expiry date is within expected timeframe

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
- [ ] DNS propagation complete

### SSL/TLS
- [ ] HTTPS access works for primary domain
- [ ] HTTPS access works for staging domain
- [ ] HTTP to HTTPS redirect works
- [ ] WWW to non-www redirect works
- [ ] SSL certificate valid and not expired

## Cost Estimate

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

After completing Task 4.3, proceed to:

1. **Task 4.4**: Configure SSL/TLS certificates via ACM
2. **Task 4.5**: Enable branch-based deployments
3. **Task 4.6**: Configure deployment callbacks/webhooks

## Files Created/Modified

### New Files
- `.kiro/specs/aws-portfolio-architecture/terraform/domain-mapping.tf` - Domain mapping configuration
- `.kiro/specs/aws-portfolio-architecture/terraform/iam-domain-management.tf` - IAM policies
- `.kiro/specs/aws-portfolio-architecture/terraform/verify-domain-mapping.sh` - Bash verification script
- `.kiro/specs/aws-portfolio-architecture/terraform/verify-domain-mapping.ps1` - PowerShell verification script
- `.kiro/specs/aws-portfolio-architecture/terraform/DOMAIN_MAPPING.md` - Terraform domain mapping guide
- `.kiro/specs/aws-portfolio-architecture/terraform/domain-mapping.example.tfvars` - Example configuration
- `.kiro/specs/aws-portfolio-architecture/domain-mapping-guide.md` - Domain mapping guide

### Modified Files
- `.kiro/specs/aws-portfolio-architecture/terraform/main.tf` - Main configuration
- `.kiro/specs/aws-portfolio-architecture/terraform/outputs.tf` - Outputs
- `.kiro/specs/aws-portfolio-architecture/terraform/README.md` - Terraform README

## Deployment Methods

### Method 1: Terraform (Recommended)
- **Time**: 15 minutes
- **Complexity**: Low
- **Commands**:
  ```bash
  cd terraform
  terraform init
  terraform plan
  terraform apply
  ```

### Method 2: AWS Console
- **Time**: 30 minutes
- **Complexity**: Medium
- **Steps**: ACM Console → Route 53 → Amplify Console

### Method 3: AWS CLI
- **Time**: 45 minutes
- **Complexity**: High
- **Use Case**: Automation and scripting

## Key Features

### ACM Certificates
- ✅ SAN certificates for multiple domains
- ✅ DNS validation
- ✅ Auto-renewal enabled
- ✅ Certificate transparency logging

### Domain Associations
- ✅ Primary domain association
- ✅ Staging domain association
- ✅ Auto-subdomain creation
- ✅ Custom subdomain configuration

### IAM Policies
- ✅ Least-privilege permissions
- ✅ GitHub Actions OIDC support
- ✅ Role-based access control
- ✅ Permission boundaries

### Documentation
- ✅ Step-by-step guides
- ✅ Verification procedures
- ✅ Troubleshooting guide
- ✅ Example configurations

## Verification

Use the verification scripts to check your configuration:

```bash
# Bash
./verify-domain-mapping.sh

# PowerShell
.\verify-domain-mapping.ps1
```

The scripts check:
- ACM certificate status
- Amplify app configuration
- Route 53 hosted zones
- DNS resolution
- HTTPS access

## Support

For issues:
1. Check the domain mapping guide
2. Review the troubleshooting section
3. Use verification scripts to diagnose issues
4. Check AWS CloudWatch logs

## Contact

For issues or questions:
1. Check the domain mapping guide
2. Review the troubleshooting section
3. Use verification scripts
4. Create an issue in the repository

---

**Task Status**: ✅ Completed  
**Completion Date**: _______________  
**Verified By**: _______________