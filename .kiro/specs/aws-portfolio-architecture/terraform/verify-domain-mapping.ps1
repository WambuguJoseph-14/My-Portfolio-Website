# Domain Mapping Verification Script (PowerShell)
# This script verifies the custom domain mapping configuration for Joseph Wambugu Portfolio

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Custom Domain Mapping Verification" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Variables
$primaryDomain = if ($env:PRIMARY_DOMAIN) { $env:PRIMARY_DOMAIN } else { "josephwambugu.com" }
$stagingDomain = if ($env:STAGING_DOMAIN) { $env:STAGING_DOMAIN } else { "staging.josephwambugu.com" }
$wwwDomain = if ($env:WWW_DOMAIN) { $env:WWW_DOMAIN } else { "www.josephwambugu.com" }
$awsRegion = if ($env:AWS_REGION) { $env:AWS_REGION } else { "us-east-1" }

Write-Host "Region: $awsRegion" -ForegroundColor Yellow
Write-Host ""

# Function to validate domain
function Validate-Domain {
    param($domain)
    $pattern = "^[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?)*$"
    return $domain -match $pattern
}

# Validate domains
Write-Host "Validating domains..." -ForegroundColor Yellow
if (-not (Validate-Domain $primaryDomain)) { Write-Host "Error: Invalid domain format: $primaryDomain" -ForegroundColor Red; exit 1 }
if (-not (Validate-Domain $stagingDomain)) { Write-Host "Error: Invalid domain format: $stagingDomain" -ForegroundColor Red; exit 1 }
if (-not (Validate-Domain $wwwDomain)) { Write-Host "Error: Invalid domain format: $wwwDomain" -ForegroundColor Red; exit 1 }
Write-Host "✓ All domains are valid" -ForegroundColor Green
Write-Host ""

# Check ACM Certificates
Write-Host "Checking ACM Certificates..." -ForegroundColor Yellow
Write-Host ""

# Get certificate ARNs
try {
    $primaryCertArn = aws acm list-certificates --query "CertificateSummaryList[?DomainName=='$primaryDomain'].CertificateArn" --output text 2>$null
    $stagingCertArn = aws acm list-certificates --query "CertificateSummaryList[?DomainName=='$stagingDomain'].CertificateArn" --output text 2>$null
    $wwwCertArn = aws acm list-certificates --query "CertificateSummaryList[?DomainName=='$wwwDomain'].CertificateArn" --output text 2>$null

    if ($primaryCertArn) {
        $primaryCertStatus = aws acm describe-certificate --certificate-arn $primaryCertArn --query "Certificate.Status" --output text
        $primaryCertExpiry = aws acm describe-certificate --certificate-arn $primaryCertArn --query "Certificate.NotAfter" --output text
        Write-Host "✓ Primary Certificate ($primaryDomain)" -ForegroundColor Green
        Write-Host "  ARN: $primaryCertArn"
        Write-Host "  Status: $primaryCertStatus"
        Write-Host "  Expiry: $primaryCertExpiry"
        
        if ($primaryCertStatus -ne "ISSUED") {
            Write-Host "  Warning: Certificate is not issued yet" -ForegroundColor Yellow
        }
    } else {
        Write-Host "✗ Primary Certificate ($primaryDomain) not found" -ForegroundColor Red
    }
    Write-Host ""

    if ($stagingCertArn) {
        $stagingCertStatus = aws acm describe-certificate --certificate-arn $stagingCertArn --query "Certificate.Status" --output text
        $stagingCertExpiry = aws acm describe-certificate --certificate-arn $stagingCertArn --query "Certificate.NotAfter" --output text
        Write-Host "✓ Staging Certificate ($stagingDomain)" -ForegroundColor Green
        Write-Host "  ARN: $stagingCertArn"
        Write-Host "  Status: $stagingCertStatus"
        Write-Host "  Expiry: $stagingCertExpiry"
        
        if ($stagingCertStatus -ne "ISSUED") {
            Write-Host "  Warning: Certificate is not issued yet" -ForegroundColor Yellow
        }
    } else {
        Write-Host "✗ Staging Certificate ($stagingDomain) not found" -ForegroundColor Red
    }
    Write-Host ""

    if ($wwwCertArn) {
        $wwwCertStatus = aws acm describe-certificate --certificate-arn $wwwCertArn --query "Certificate.Status" --output text
        $wwwCertExpiry = aws acm describe-certificate --certificate-arn $wwwCertArn --query "Certificate.NotAfter" --output text
        Write-Host "✓ WWW Certificate ($wwwDomain)" -ForegroundColor Green
        Write-Host "  ARN: $wwwCertArn"
        Write-Host "  Status: $wwwCertStatus"
        Write-Host "  Expiry: $wwwCertExpiry"
        
        if ($wwwCertStatus -ne "ISSUED") {
            Write-Host "  Warning: Certificate is not issued yet" -ForegroundColor Yellow
        }
    } else {
        Write-Host "✗ WWW Certificate ($wwwDomain) not found" -ForegroundColor Red
    }
} catch {
    Write-Host "Error checking ACM certificates: $_" -ForegroundColor Red
}
Write-Host ""

# Check Amplify Apps
Write-Host "Checking Amplify Apps..." -ForegroundColor Yellow
Write-Host ""

try {
    $amplifyApps = aws amplify list-apps --query "apps[].{Name:name, AppId:appId, Domain:defaultDomain}" --output table
    
    if ($amplifyApps) {
        Write-Host "$amplifyApps"
        Write-Host ""
        
        $primaryApp = aws amplify list-apps --query "apps[?contains(name, '$primaryDomain')].appId" --output text
        $stagingApp = aws amplify list-apps --query "apps[?contains(name, '$stagingDomain')].appId" --output text
        
        if ($primaryApp) {
            Write-Host "✓ Primary Amplify App found: $primaryApp" -ForegroundColor Green
        } else {
            Write-Host "✗ Primary Amplify App not found" -ForegroundColor Red
        }
        
        if ($stagingApp) {
            Write-Host "✓ Staging Amplify App found: $stagingApp" -ForegroundColor Green
        } else {
            Write-Host "✗ Staging Amplify App not found" -ForegroundColor Red
        }
    } else {
        Write-Host "No Amplify apps found" -ForegroundColor Yellow
    }
} catch {
    Write-Host "Error checking Amplify apps: $_" -ForegroundColor Red
}
Write-Host ""

# Check Route 53 Hosted Zones
Write-Host "Checking Route 53 Hosted Zones..." -ForegroundColor Yellow
Write-Host ""

try {
    $hostedZones = aws route53 list-hosted-zones --query "hostedZones[].{Name:Name, Id:id}" --output table
    
    if ($hostedZones) {
        Write-Host "$hostedZones"
        Write-Host ""
        
        $primaryZone = aws route53 list-hosted-zones --query "hostedZones[?contains(name, '$primaryDomain')].id" --output text
        $stagingZone = aws route53 list-hosted-zones --query "hostedZones[?contains(name, '$stagingDomain')].id" --output text
        
        if ($primaryZone) {
            Write-Host "✓ Primary Hosted Zone found: $primaryZone" -ForegroundColor Green
            
            $primaryARecord = aws route53 list-resource-record-sets --hosted-zone-id $primaryZone --query "ResourceRecordSets[?Name=='$primaryDomain.' && Type=='A'].Name" --output text
            if ($primaryARecord) {
                Write-Host "  ✓ Primary A record exists" -ForegroundColor Green
            } else {
                Write-Host "  ✗ Primary A record not found" -ForegroundColor Red
            }
        } else {
            Write-Host "✗ Primary Hosted Zone not found" -ForegroundColor Red
        }
        Write-Host ""
        
        if ($stagingZone) {
            Write-Host "✓ Staging Hosted Zone found: $stagingZone" -ForegroundColor Green
            
            $stagingARecord = aws route53 list-resource-record-sets --hosted-zone-id $stagingZone --query "ResourceRecordSets[?Name=='$stagingDomain.' && Type=='A'].Name" --output text
            if ($stagingARecord) {
                Write-Host "  ✓ Staging A record exists" -ForegroundColor Green
            } else {
                Write-Host "  ✗ Staging A record not found" -ForegroundColor Red
            }
        } else {
            Write-Host "✗ Staging Hosted Zone not found" -ForegroundColor Red
        }
    } else {
        Write-Host "No Route 53 hosted zones found" -ForegroundColor Yellow
    }
} catch {
    Write-Host "Error checking Route 53 hosted zones: $_" -ForegroundColor Red
}
Write-Host ""

# Check IAM Roles
Write-Host "Checking IAM Roles..." -ForegroundColor Yellow
Write-Host ""

try {
    $iamRole = aws iam list-roles --query "roles[?contains(roleName, 'domain-management')].roleName" --output text
    
    if ($iamRole) {
        Write-Host "✓ Domain Management IAM Role found: $iamRole" -ForegroundColor Green
    } else {
        Write-Host "✗ Domain Management IAM Role not found" -ForegroundColor Red
    }
} catch {
    Write-Host "Error checking IAM roles: $_" -ForegroundColor Red
}
Write-Host ""

# DNS Resolution Test
Write-Host "Testing DNS Resolution..." -ForegroundColor Yellow
Write-Host ""

# Test primary domain
Write-Host "Testing $primaryDomain..." -ForegroundColor Yellow
if (Get-Command "nslookup" -ErrorAction SilentlyContinue) {
    $primaryDns = nslookup $primaryDomain 2>$null | Select-String "Address:" | Select-Object -Last 1 | ForEach-Object { $_.ToString().Split()[-1] }
    if ($primaryDns) {
        Write-Host "  ✓ DNS resolved: $primaryDns" -ForegroundColor Green
    } else {
        Write-Host "  ✗ DNS not resolved" -ForegroundColor Red
    }
} else {
    Write-Host "  nslookup not available" -ForegroundColor Yellow
}
Write-Host ""

# Test staging domain
Write-Host "Testing $stagingDomain..." -ForegroundColor Yellow
if (Get-Command "nslookup" -ErrorAction SilentlyContinue) {
    $stagingDns = nslookup $stagingDomain 2>$null | Select-String "Address:" | Select-Object -Last 1 | ForEach-Object { $_.ToString().Split()[-1] }
    if ($stagingDns) {
        Write-Host "  ✓ DNS resolved: $stagingDns" -ForegroundColor Green
    } else {
        Write-Host "  ✗ DNS not resolved" -ForegroundColor Red
    }
} else {
    Write-Host "  nslookup not available" -ForegroundColor Yellow
}
Write-Host ""

# HTTPS Test
Write-Host "Testing HTTPS Access..." -ForegroundColor Yellow
Write-Host ""

# Test primary domain
Write-Host "Testing https://$primaryDomain..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "https://$primaryDomain" -Method Head -TimeoutSec 10 -ErrorAction SilentlyContinue
    if ($response.StatusCode -eq 200) {
        Write-Host "  ✓ HTTPS accessible (200)" -ForegroundColor Green
    } elseif ($response.StatusCode -eq 301 -or $response.StatusCode -eq 302) {
        Write-Host "  ✓ HTTPS accessible (redirect)" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ HTTPS accessible (status: $($response.StatusCode))" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ✗ HTTPS not accessible (connection failed)" -ForegroundColor Red
}
Write-Host ""

# Test staging domain
Write-Host "Testing https://$stagingDomain..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "https://$stagingDomain" -Method Head -TimeoutSec 10 -ErrorAction SilentlyContinue
    if ($response.StatusCode -eq 200) {
        Write-Host "  ✓ HTTPS accessible (200)" -ForegroundColor Green
    } elseif ($response.StatusCode -eq 301 -or $response.StatusCode -eq 302) {
        Write-Host "  ✓ HTTPS accessible (redirect)" -ForegroundColor Green
    } else {
        Write-Host "  ⚠ HTTPS accessible (status: $($response.StatusCode))" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ✗ HTTPS not accessible (connection failed)" -ForegroundColor Red
}
Write-Host ""

# Summary
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Verification Summary" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "Domains configured:" -ForegroundColor Yellow
Write-Host "  - Primary: $primaryDomain"
Write-Host "  - Staging: $stagingDomain"
Write-Host "  - WWW: $wwwDomain"
Write-Host ""

Write-Host "Status:" -ForegroundColor Yellow
Write-Host "  - ACM Certificates: (check above)"
Write-Host "  - Amplify Apps: (check above)"
Write-Host "  - Hosted Zones: (check above)"
Write-Host ""

Write-Host "Note: This script provides a basic verification. For complete verification," -ForegroundColor Yellow
Write-Host "refer to the domain-mapping-guide.md file." -ForegroundColor Yellow