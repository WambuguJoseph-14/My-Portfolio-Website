# Custom Domain Mapping - Terraform Configuration

This directory contains Terraform configurations for setting up custom domain mapping with ACM certificates for the Joseph Wambugu Portfolio website.

## Overview

This configuration implements:
- ACM certificates for primary and staging domains
- Domain associations with AWS Amplify
- Route 53 DNS records for custom domains
- IAM policies for domain management
- SSL/TLS redirect configuration

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform installed (v1.0+)
- GitHub repository connected to Amplify
- Route 53 hosted zones created (or will be created by Terraform)

## Files

- `domain-mapping.tf` - Main domain mapping configuration
- `iam-domain-management.tf` - IAM policies for domain management
- `domain-mapping.example.tfvars` - Example variable values
- `main.tf` - Main Terraform configuration
- `variables.tf` - Input variables
- `outputs.tf` - Output values
- `README.md` - This documentation

## Usage

### Step 1: Copy Example Variables

```bash
cp domain-mapping.example.tfvars domain-mapping.tfvars
```

### Step 2: Update Variables

Edit `domain-mapping.tfvars` with your values:

```hcl
primary_domain            = "josephwambugu.com"
staging_domain            = "staging.josephwambugu.com"
www_domain                = "www.josephwambugu.com"

environment               = "production"

enable_acm_certificates   = true
enable_domain_association = true
enable_ssl_redirect       = true
enable_www_redirect       = true

certificate_wait_timeout  = "30m"

# Optional - if not provided, Terraform creates them
hosted_zone_id            = ""
staging_hosted_zone_id    = ""

amplify_app_id            = ""
```

### Step 3: Initialize Terraform

```bash
terraform init
```

### Step 4: Review Plan

```bash
terraform plan -var-file=domain-mapping.tfvars
```

### Step 5: Apply Configuration

```bash
terraform apply -var-file=domain-mapping.tfvars
```

## Configuration Options

### Certificate Settings

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `enable_acm_certificates` | bool | `true` | Enable ACM certificate creation |
| `certificate_wait_timeout` | string | `"30m"` | Timeout for certificate validation |

### Domain Settings

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `primary_domain` | string | `"josephwambugu.com"` | Primary domain name |
| `staging_domain` | string | `"staging.josephwambugu.com"` | Staging domain name |
| `www_domain` | string | `"www.josephwambugu.com"` | WWW subdomain |
| `enable_domain_association` | bool | `true` | Enable domain association with Amplify |
| `enable_ssl_redirect` | bool | `true` | Enable HTTP to HTTPS redirect |
| `enable_www_redirect` | bool | `true` | Enable www to non-www redirect |

### Route 53 Settings

| Variable | Type | Default | Description |
|----------|------|---------|-------------|
| `hosted_zone_id` | string | `""` | Route 53 hosted zone ID for primary domain |
| `staging_hosted_zone_id` | string | `""` | Route 53 hosted zone ID for staging domain |

## Outputs

### ACM Certificates

- `primary_certificate_arn` - Primary domain certificate ARN
- `staging_certificate_arn` - Staging domain certificate ARN
- `www_certificate_arn` - WWW domain certificate ARN
- `primary_certificate_domain_validation_options` - Primary domain validation options

### Domain Associations

- `domain_association_primary` - Primary domain association details
- `domain_association_staging` - Staging domain association details

### Route 53 Records

- `primary_a_record_fqdn` - Primary domain A record FQDN
- `staging_a_record_fqdn` - Staging domain A record FQDN
- `www_cname_record_fqdn` - WWW domain CNAME record FQDN

### IAM Roles and Policies

- `domain_management_role_arn` - IAM role ARN for domain management
- `github_domain_management_role_arn` - IAM role ARN for GitHub domain management
- `acm_certificates_policy_arn` - ACM certificates policy ARN
- `route53_dns_validation_policy_arn` - Route 53 DNS validation policy ARN

## DNS Validation

### Manual Validation

1. Get validation records:
```bash
aws acm describe-certificate \
  --certificate-arn arn:aws:acm:us-east-1:{ACCOUNT_ID}:certificate/{CERTIFICATE_ID} \
  --query "Certificate.DomainValidationOptions"
```

2. Create DNS records in Route 53:
```bash
aws route53 change-resource-record-sets \
  --hosted-zone-id {HOSTED_ZONE_ID} \
  --change-batch '{...}'
```

### Automatic Validation

Terraform automatically creates DNS validation records when:
- `hosted_zone_id` is provided
- `enable_acm_certificates` is `true`

## Troubleshooting

### Certificate Validation Issues

If certificates remain in "Pending validation" state:

1. Verify DNS validation records exist:
```bash
aws route53 list-resource-record-sets \
  --hosted-zone-id {HOSTED_ZONE_ID} \
  --query "ResourceRecordSets[?Type=='CNAME']"
```

2. Check certificate status:
```bash
aws acm describe-certificate \
  --certificate-arn {CERTIFICATE_ARN}
```

### Domain Association Issues

If domain association fails:

1. Verify ACM certificate is issued:
```bash
aws acm describe-certificate \
  --certificate-arn {CERTIFICATE_ARN} \
  --query "Certificate.Status"
```

2. Check IAM permissions:
```bash
aws iam get-role --role-name amplify-production-domain-management-role
```

## Cost Estimate

- ACM: $0 (basic certificates)
- Route 53: $1.00/month (2 hosted zones)
- Amplify: $10-20/month
- **Total**: ~$11-21/month

## Next Steps

After domain mapping is complete:

1. Verify DNS propagation
2. Test HTTPS access
3. Configure WAF (optional)
4. Set up CloudWatch monitoring

## Support

For issues:
1. Check Terraform logs: `terraform apply -verbose`
2. Review AWS CloudWatch logs
3. Verify IAM permissions
4. Check Route 53 health checks

## References

- [AWS ACM Documentation](https://docs.aws.amazon.com/acm/)
- [AWS Amplify Documentation](https://docs.aws.amazon.com/amplify/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)