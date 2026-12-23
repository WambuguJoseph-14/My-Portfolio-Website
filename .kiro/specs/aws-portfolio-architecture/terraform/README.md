# AWS Portfolio Architecture - Terraform Configuration

This directory contains Terraform configurations for deploying the Joseph Wambugu Portfolio website on AWS.

## Overview

This infrastructure implements:
- AWS Amplify for hosting static React portfolio website
- ACM for SSL/TLS certificates
- Route 53 for DNS management
- IAM for identity and access management
- CloudWatch for monitoring and logging

## Files

### Main Configuration
- `main.tf` - Main Terraform configuration
- `variables.tf` - Input variables
- `outputs.tf` - Output values
- `backend.tf` - Backend configuration for remote state

### Modules
- `acm-certificates.tf` - ACM certificate configuration
- `amplify-integration.tf` - Amplify integration
- `route53-dns-records.tf` - Route 53 DNS records
- `route53-hosted-zones.tf` - Route 53 hosted zones
- `iam-least-privilege.tf` - IAM least-privilege policies
- `domain-mapping.tf` - Custom domain mapping (NEW)
- `iam-domain-management.tf` - IAM for domain management (NEW)

### Documentation
- `README.md` - This file
- `DOMAIN_MAPPING.md` - Custom domain mapping guide
- `build-spec.yml` - Build specification for Amplify

### Examples
- `example.tfvars` - Example variable values
- `domain-mapping.example.tfvars` - Domain mapping example

### Verification
- `verify-domain-mapping.sh` - Domain mapping verification script (Bash)
- `verify-domain-mapping.ps1` - Domain mapping verification script (PowerShell)

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform installed (v1.0+)
- GitHub repository for CI/CD

## Quick Start

### Step 1: Initialize Terraform

```bash
terraform init
```

### Step 2: Configure Variables

Copy the example variables file:

```bash
cp example.tfvars terraform.tfvars
```

Edit `terraform.tfvars` with your values:

```hcl
account_id     = "123456789012"
region         = "us-east-1"
primary_domain = "josephwambugu.com"
staging_domain = "staging.josephwambugu.com"
```

### Step 3: Review Plan

```bash
terraform plan -var-file=terraform.tfvars
```

### Step 4: Apply Configuration

```bash
terraform apply -var-file=terraform.tfvars
```

### Step 5: Verify Domain Mapping

```bash
# Bash
./verify-domain-mapping.sh

# PowerShell
.\verify-domain-mapping.ps1
```

## Configuration

### Domain Mapping

Custom domain mapping is implemented in `domain-mapping.tf`. Key features:

- ACM certificates for primary and staging domains
- Domain associations with Amplify
- Route 53 DNS records for custom domains
- IAM policies for domain management

See `DOMAIN_MAPPING.md` for detailed instructions.

### IAM Policies

IAM policies are defined in `iam-least-privilege.tf`. The configuration includes:

- Deployment role for GitHub Actions
- Read-only monitoring role
- Permission boundaries
- Least-privilege policies

### Route 53

Route 53 configuration is in `route53-dns-records.tf`. Features:

- Primary and staging hosted zones
- A/AAAA records for custom domains
- DNS validation records for ACM
- Health checks for failover

## Domain Mapping Guide

For detailed instructions on setting up custom domain mapping, see:

- [`DOMAIN_MAPPING.md`](./DOMAIN_MAPPING.md) - Complete domain mapping guide
- [`domain-mapping-guide.md`](../domain-mapping-guide.md) - AWS console guide

## Verification

Use the verification scripts to check your configuration:

```bash
# Bash
./verify-domain-mapping.sh

# PowerShell
.\verify-domain-mapping.ps1
```

## Cost Estimate

- ACM: $0 (basic certificates)
- Route 53: $1.00/month (2 hosted zones)
- Amplify: $10-20/month
- **Total**: ~$11-21/month

## troubleshooting

### Common Issues

1. **Certificate Validation Failed**
   - Verify DNS validation records exist in Route 53
   - Check certificate status: `aws acm describe-certificate`
   - Wait for DNS propagation (up to 30 minutes)

2. **Domain Association Failed**
   - Verify ACM certificate is issued (not pending)
   - Check IAM permissions for domain association
   - Ensure hosted zone exists for domain

3. **DNS Propagation Issues**
   - Wait for TTL to expire (default 300 seconds)
   - Clear local DNS cache
   - Use `dig` or `nslookup` to check name server responses

For more troubleshooting steps, see the domain mapping guide.

## Next Steps

After deploying the infrastructure:

1. **Connect GitHub Repository** to Amplify
2. **Configure Build Settings** for your React app
3. **Set Up Monitoring** with CloudWatch
4. **Implement WAF** for web application protection

## Support

For issues:
1. Check Terraform logs: `terraform apply -verbose`
2. Review AWS CloudWatch logs
3. Verify IAM permissions
4. Check Route 53 health checks

## References

- [AWS Documentation](https://docs.aws.amazon.com/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Amplify Documentation](https://docs.aws.amazon.com/amplify/)

## License

This configuration is provided as-is for educational and commercial use.