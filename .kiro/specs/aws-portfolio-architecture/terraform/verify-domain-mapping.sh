#!/bin/bash

# Domain Mapping Verification Script
# This script verifies the custom domain mapping configuration for Joseph Wambugu Portfolio

set -e

echo "=========================================="
echo "Custom Domain Mapping Verification"
echo "=========================================="
echo ""

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo "Error: AWS CLI is not installed"
    exit 1
fi

# Check if Terraform is installed
if ! command -v terraform &> /dev/null; then
    echo "Warning: Terraform is not installed"
fi

# Get current region
AWS_REGION="${AWS_REGION:-us-east-1}"
echo "Region: $AWS_REGION"
echo ""

# Variables
PRIMARY_DOMAIN="${PRIMARY_DOMAIN:-josephwambugu.com}"
STAGING_DOMAIN="${STAGING_DOMAIN:-staging.josephwambugu.com}"
WWW_DOMAIN="${WWW_DOMAIN:-www.josephwambugu.com}"

# Function to check if domain is valid
validate_domain() {
    local domain="$1"
    if [[ ! "$domain" =~ ^[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?)*$ ]]; then
        echo "Error: Invalid domain format: $domain"
        return 1
    fi
    return 0
}

# Validate domains
echo "Validating domains..."
validate_domain "$PRIMARY_DOMAIN" || exit 1
validate_domain "$STAGING_DOMAIN" || exit 1
validate_domain "$WWW_DOMAIN" || exit 1
echo "✓ All domains are valid"
echo ""

# Check ACM Certificates
echo "Checking ACM Certificates..."
echo ""

# Get certificate ARNs
PRIMARY_CERT_ARN=$(aws acm list-certificates --query "CertificateSummaryList[?DomainName=='$PRIMARY_DOMAIN'].CertificateArn" --output text 2>/dev/null)
STAGING_CERT_ARN=$(aws acm list-certificates --query "CertificateSummaryList[?DomainName=='$STAGING_DOMAIN'].CertificateArn" --output text 2>/dev/null)
WWW_CERT_ARN=$(aws acm list-certificates --query "CertificateSummaryList[?DomainName=='$WWW_DOMAIN'].CertificateArn" --output text 2>/dev/null)

if [ -n "$PRIMARY_CERT_ARN" ]; then
    PRIMARY_CERT_STATUS=$(aws acm describe-certificate --certificate-arn "$PRIMARY_CERT_ARN" --query "Certificate.Status" --output text)
    PRIMARY_CERT_EXPIRY=$(aws acm describe-certificate --certificate-arn "$PRIMARY_CERT_ARN" --query "Certificate.NotAfter" --output text)
    echo "✓ Primary Certificate ($PRIMARY_DOMAIN)"
    echo "  ARN: $PRIMARY_CERT_ARN"
    echo "  Status: $PRIMARY_CERT_STATUS"
    echo "  Expiry: $PRIMARY_CERT_EXPIRY"
    
    if [ "$PRIMARY_CERT_STATUS" != "ISSUED" ]; then
        echo "  Warning: Certificate is not issued yet"
    fi
else
    echo "✗ Primary Certificate ($PRIMARY_DOMAIN) not found"
fi

echo ""

if [ -n "$STAGING_CERT_ARN" ]; then
    STAGING_CERT_STATUS=$(aws acm describe-certificate --certificate-arn "$STAGING_CERT_ARN" --query "Certificate.Status" --output text)
    STAGING_CERT_EXPIRY=$(aws acm describe-certificate --certificate-arn "$STAGING_CERT_ARN" --query "Certificate.NotAfter" --output text)
    echo "✓ Staging Certificate ($STAGING_DOMAIN)"
    echo "  ARN: $STAGING_CERT_ARN"
    echo "  Status: $STAGING_CERT_STATUS"
    echo "  Expiry: $STAGING_CERT_EXPIRY"
    
    if [ "$STAGING_CERT_STATUS" != "ISSUED" ]; then
        echo "  Warning: Certificate is not issued yet"
    fi
else
    echo "✗ Staging Certificate ($STAGING_DOMAIN) not found"
fi

echo ""

if [ -n "$WWW_CERT_ARN" ]; then
    WWW_CERT_STATUS=$(aws acm describe-certificate --certificate-arn "$WWW_CERT_ARN" --query "Certificate.Status" --output text)
    WWW_CERT_EXPIRY=$(aws acm describe-certificate --certificate-arn "$WWW_CERT_ARN" --query "Certificate.NotAfter" --output text)
    echo "✓ WWW Certificate ($WWW_DOMAIN)"
    echo "  ARN: $WWW_CERT_ARN"
    echo "  Status: $WWW_CERT_STATUS"
    echo "  Expiry: $WWW_CERT_EXPIRY"
    
    if [ "$WWW_CERT_STATUS" != "ISSUED" ]; then
        echo "  Warning: Certificate is not issued yet"
    fi
else
    echo "✗ WWW Certificate ($WWW_DOMAIN) not found"
fi

echo ""

# Check Amplify Apps
echo "Checking Amplify Apps..."
echo ""

# Get Amplify apps
AMPLIFY_APPS=$(aws amplify list-apps --query "apps[].{Name:name, AppId:appId, Domain:defaultDomain}" --output table)

if [ -n "$AMPLIFY_APPS" ]; then
    echo "$AMPLIFY_APPS"
    echo ""
    
    # Check for our apps
    PRIMARY_APP=$(aws amplify list-apps --query "apps[?contains(name, '$PRIMARY_DOMAIN')].appId" --output text)
    STAGING_APP=$(aws amplify list-apps --query "apps[?contains(name, '$STAGING_DOMAIN')].appId" --output text)
    
    if [ -n "$PRIMARY_APP" ]; then
        echo "✓ Primary Amplify App found: $PRIMARY_APP"
    else
        echo "✗ Primary Amplify App not found"
    fi
    
    if [ -n "$STAGING_APP" ]; then
        echo "✓ Staging Amplify App found: $STAGING_APP"
    else
        echo "✗ Staging Amplify App not found"
    fi
else
    echo "No Amplify apps found"
fi

echo ""

# Check Route 53 Hosted Zones
echo "Checking Route 53 Hosted Zones..."
echo ""

# Get hosted zones
HOSTED_ZONES=$(aws route53 list-hosted-zones --query "hostedZones[].{Name:Name, Id:id}" --output table)

if [ -n "$HOSTED_ZONES" ]; then
    echo "$HOSTED_ZONES"
    echo ""
    
    # Check for our hosted zones
    PRIMARY_ZONE=$(aws route53 list-hosted-zones --query "hostedZones[?contains(name, '$PRIMARY_DOMAIN')].id" --output text)
    STAGING_ZONE=$(aws route53 list-hosted-zones --query "hostedZones[?contains(name, '$STAGING_DOMAIN')].id" --output text)
    
    if [ -n "$PRIMARY_ZONE" ]; then
        echo "✓ Primary Hosted Zone found: $PRIMARY_ZONE"
        
        # Check DNS records
        PRIMARY_A_RECORD=$(aws route53 list-resource-record-sets --hosted-zone-id "$PRIMARY_ZONE" --query "ResourceRecordSets[?Name=='$PRIMARY_DOMAIN.' && Type=='A'].Name" --output text)
        if [ -n "$PRIMARY_A_RECORD" ]; then
            echo "  ✓ Primary A record exists"
        else
            echo "  ✗ Primary A record not found"
        fi
    else
        echo "✗ Primary Hosted Zone not found"
    fi
    
    echo ""
    
    if [ -n "$STAGING_ZONE" ]; then
        echo "✓ Staging Hosted Zone found: $STAGING_ZONE"
        
        # Check DNS records
        STAGING_A_RECORD=$(aws route53 list-resource-record-sets --hosted-zone-id "$STAGING_ZONE" --query "ResourceRecordSets[?Name=='$STAGING_DOMAIN.' && Type=='A'].Name" --output text)
        if [ -n "$STAGING_A_RECORD" ]; then
            echo "  ✓ Staging A record exists"
        else
            echo "  ✗ Staging A record not found"
        fi
    else
        echo "✗ Staging Hosted Zone not found"
    fi
else
    echo "No Route 53 hosted zones found"
fi

echo ""

# Check IAM Roles
echo "Checking IAM Roles..."
echo ""

IAM_ROLE=$(aws iam list-roles --query "roles[?contains(roleName, 'domain-management')].roleName" --output text)

if [ -n "$IAM_ROLE" ]; then
    echo "✓ Domain Management IAM Role found: $IAM_ROLE"
else
    echo "✗ Domain Management IAM Role not found"
fi

echo ""

# DNS Resolution Test
echo "Testing DNS Resolution..."
echo ""

# Test primary domain
echo "Testing $PRIMARY_DOMAIN..."
if command -v dig &> /dev/null; then
    PRIMARY_DNS=$(dig +short "$PRIMARY_DOMAIN" 2>/dev/null | head -1)
    if [ -n "$PRIMARY_DNS" ]; then
        echo "  ✓ DNS resolved: $PRIMARY_DNS"
    else
        echo "  ✗ DNS not resolved"
    fi
else
    echo "  dig not available, using nslookup"
    PRIMARY_DNS=$(nslookup "$PRIMARY_DOMAIN" 2>/dev/null | grep "Address:" | tail -1 | awk '{print $2}')
    if [ -n "$PRIMARY_DNS" ]; then
        echo "  ✓ DNS resolved: $PRIMARY_DNS"
    else
        echo "  ✗ DNS not resolved"
    fi
fi

echo ""

# Test staging domain
echo "Testing $STAGING_DOMAIN..."
if command -v dig &> /dev/null; then
    STAGING_DNS=$(dig +short "$STAGING_DOMAIN" 2>/dev/null | head -1)
    if [ -n "$STAGING_DNS" ]; then
        echo "  ✓ DNS resolved: $STAGING_DNS"
    else
        echo "  ✗ DNS not resolved"
    fi
else
    echo "  dig not available, using nslookup"
    STAGING_DNS=$(nslookup "$STAGING_DOMAIN" 2>/dev/null | grep "Address:" | tail -1 | awk '{print $2}')
    if [ -n "$STAGING_DNS" ]; then
        echo "  ✓ DNS resolved: $STAGING_DNS"
    else
        echo "  ✗ DNS not resolved"
    fi
fi

echo ""

# HTTPS Test
echo "Testing HTTPS Access..."
echo ""

# Test primary domain
echo "Testing https://$PRIMARY_DOMAIN..."
HTTPS_RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" --resolve "$PRIMARY_DOMAIN:443:127.0.0.1" "https://$PRIMARY_DOMAIN" 2>/dev/null || echo "000")

if [ "$HTTPS_RESPONSE" == "200" ]; then
    echo "  ✓ HTTPS accessible (200)"
elif [ "$HTTPS_RESPONSE" == "301" ] || [ "$HTTPS_RESPONSE" == "302" ]; then
    echo "  ✓ HTTPS accessible (redirect)"
elif [ "$HTTPS_RESPONSE" == "000" ]; then
    echo "  ✗ HTTPS not accessible (connection failed)"
else
    echo "  ⚠ HTTPS accessible (status: $HTTPS_RESPONSE)"
fi

echo ""

# Test staging domain
echo "Testing https://$STAGING_DOMAIN..."
HTTPS_RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" --resolve "$STAGING_DOMAIN:443:127.0.0.1" "https://$STAGING_DOMAIN" 2>/dev/null || echo "000")

if [ "$HTTPS_RESPONSE" == "200" ]; then
    echo "  ✓ HTTPS accessible (200)"
elif [ "$HTTPS_RESPONSE" == "301" ] || [ "$HTTPS_RESPONSE" == "302" ]; then
    echo "  ✓ HTTPS accessible (redirect)"
elif [ "$HTTPS_RESPONSE" == "000" ]; then
    echo "  ✗ HTTPS not accessible (connection failed)"
else
    echo "  ⚠ HTTPS accessible (status: $HTTPS_RESPONSE)"
fi

echo ""

# Summary
echo "=========================================="
echo "Verification Summary"
echo "=========================================="
echo ""

echo "Domains configured:"
echo "  - Primary: $PRIMARY_DOMAIN"
echo "  - Staging: $STAGING_DOMAIN"
echo "  - WWW: $WWW_DOMAIN"
echo ""

echo "Status:"
CERT_COUNT=0
if [ -n "$PRIMARY_CERT_ARN" ]; then CERT_COUNT=$((CERT_COUNT + 1)); fi
if [ -n "$STAGING_CERT_ARN" ]; then CERT_COUNT=$((CERT_COUNT + 1)); fi
if [ -n "$WWW_CERT_ARN" ]; then CERT_COUNT=$((CERT_COUNT + 1)); fi

echo "  - ACM Certificates: $CERT_COUNT/3"
echo "  - Amplify Apps: $(echo "$AMPLIFY_APPS" | grep -c "App" || echo "0")"
echo "  - Hosted Zones: $(echo "$HOSTED_ZONES" | grep -c "Hosted Zone" || echo "0")"
echo ""

echo "Note: This script provides a basic verification. For complete verification,"
echo "refer to the domain-mapping-guide.md file."