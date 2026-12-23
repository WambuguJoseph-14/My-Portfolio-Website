# IAM Least-Privilege Access Controls - Security Best Practices

## Overview

This document provides comprehensive guidance for implementing least-privilege access controls for AWS Amplify portfolio deployment.

## 1. IAM Policy Design Principles

### 1.1 Core Principles

**Principle of Least Privilege:**
- Grant only the permissions required to perform a task
- Deny all permissions not explicitly allowed
- Scope permissions to specific resources using ARNs
- Use conditions to restrict access based on context

**Resource-Level Permissions:**
- Always specify resource ARNs instead of using wildcards (`*`)
- Use specific resource identifiers (App IDs, Distribution IDs, etc.)
- Implement resource-based policies where possible

**Permission Scoping:**
- Separate policies by function (deployment, monitoring, certificate)
- Use permission boundaries to define maximum privileges
- Implement service control policies for organizational governance

### 1.2 Policy Evaluation Logic

**AWS IAM Policy Evaluation:**
1. **Deny overrides Allow**: Explicit deny always wins
2. **Resource-based policies override principal policies**: Bucket policies take precedence
3. **Permission boundaries limit maximum privileges**: Roles cannot exceed the boundary
4. **SCPs limit what's allowed across the organization**: Service control policies define organizational boundaries

**Evaluation Order:**
1. Resource-based policies
2. IAM policies (user, group, role)
3. Permission boundaries
4. SCPs
5. Session policies

## 2. Deployment IAM Policies

### 2.1 GitHub Actions Deployment Policy

**Key Security Features:**
- Specific Amplify app and branch targeting
- Limited CloudFront invalidation to specific distribution
- S3 access restricted to specific artifact bucket
- Session duration limits (1-2 hours)
- Route 53 access limited to specific hosted zones

**Implementation:**
```json
{
  "Sid": "AmplifyDeploymentSpecificApp",
  "Effect": "Allow",
  "Action": [
    "amplify:CreateDeployment",
    "amplify:GetApp",
    "amplify:GetBranch"
  ],
  "Resource": [
    "arn:aws:amplify:us-east-1:{ACCOUNT_ID}:apps/{AMPLIFY_APP_ID}",
    "arn:aws:amplify:us-east-1:{ACCOUNT_ID}:apps/{AMPLIFY_APP_ID}/branches/{BRANCH_NAME}"
  ]
}
```

**Best Practices:**
- Use separate policies for production vs staging
- Implement session duration limits
- Require MFA for production deployments
- Enable CloudTrail logging for all operations

### 2.2 Environment-Specific Policies

**Production:**
- 1-hour session duration
- MFA required
- Read-only monitoring access
- Limited deployment permissions

**Staging:**
- 2-hour session duration
- No MFA requirement
- Full deployment permissions

**Development:**
- 1-hour session duration
- Flexible permissions
- Testing-friendly policies

## 3. Monitoring IAM Policies

### 3.1 Read-Only Monitoring Policy

**Key Security Features:**
- No write permissions for production resources
- Read-only access to CloudWatch logs
- Read-only access to Amplify configuration
- No certificate management permissions

**Implementation:**
```json
{
  "Sid": "CloudWatchLogsReadOnlyAccess",
  "Effect": "Allow",
  "Action": [
    "logs:DescribeLogGroups",
    "logs:GetLogEvents",
    "logs:FilterLogEvents"
  ],
  "Resource": [
    "arn:aws:logs:us-east-1:{ACCOUNT_ID}:log-group:/aws/amplify/*"
  ]
}
```

**Best Practices:**
- Use separate role for monitoring
- Rotate access keys regularly
- Enable CloudTrail for audit trail
- Set up monitoring alerts

## 4. Certificate Management Policies

### 4.1 ACM Certificate Policy

**Key Security Features:**
- Domain-specific certificate requests
- DNS validation limited to specific hosted zones
- No wildcard certificate permissions outside approved domains

**Implementation:**
```json
{
  "Sid": "ACMRequestSpecificDomains",
  "Effect": "Allow",
  "Action": [
    "acm:RequestCertificate",
    "acm:DescribeCertificate"
  ],
  "Resource": "*",
  "Condition": {
    "StringEquals": {
      "acm:DomainName": [
        "josephwambugu.com",
        "*.josephwambugu.com"
      ]
    }
  }
}
```

**Best Practices:**
- Use DNS validation instead of email validation
- Implement certificate rotation policies
- Enable certificate transparency logging
- Monitor certificate expiration

## 5. Permission Boundaries

### 5.1 Permission Boundary Design

**Purpose:**
- Define maximum permissions that can be granted
- Prevent privilege escalation
- Provide organizational governance

**Key Features:**
- Restricts role creation and modification
- Limits resource access based on naming patterns
- Prevents access to dangerous services
- Requires MFA for critical operations

**Implementation:**
```json
{
  "Sid": "DenyHighRiskIAMActions",
  "Effect": "Deny",
  "Action": [
    "iam:CreateUser",
    "iam:DeleteUser",
    "iam:CreateAccessKey",
    "iam:DeleteAccessKey"
  ],
  "Resource": "*"
}
```

**Best Practices:**
- Apply to all IAM roles
- Review and update periodically
- Monitor boundary violations
- Document permission requirements

## 6. Resource-Based Policies

### 6.1 S3 Bucket Policy

**Key Security Features:**
- Block public access entirely
- Require encryption for all uploads
- Require MFA for deletions
- Allow only specific roles to access

**Implementation:**
```json
{
  "Sid": "DenyPublicAccess",
  "Effect": "Deny",
  "Principal": "*",
  "Action": "s3:*",
  "Resource": [
    "arn:aws:s3:::{BUCKET_NAME}",
    "arn:aws:s3:::{BUCKET_NAME}/*"
  ],
  "Condition": {
    "Bool": {
      "aws:SecureTransport": "false"
    }
  }
}
```

**Best Practices:**
- Enable bucket versioning
- Configure server-side encryption
- Implement access logging
- Regular access reviews

### 6.2 CloudFront Origin Access Identity

**Purpose:**
- Prevent direct S3 access
- Ensure all traffic goes through CloudFront
- Enable CloudFront-specific security features

**Implementation:**
```hcl
resource "aws_cloudfront_origin_access_identity" "oai" {
  comment = "OAI for Amplify artifacts"
}

resource "aws_s3_bucket_policy" "artifacts" {
  bucket = aws_s3_bucket.artifacts.id

  policy = jsonencode({
    Statement = [
      {
        Sid = "AllowCloudFrontOAIAccess"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::cloudfront:user/CloudFront Origin Access Identity ${aws_cloudfront_origin_access_identity.oai.id}"
        }
        Action = [
          "s3:GetObject"
        ]
        Resource = "arn:aws:s3:::${aws_s3_bucket.artifacts.id}/*"
      }
    ]
  })
}
```

**Best Practices:**
- Use OAI for all CloudFront distributions
- Rotate OAI identities periodically
- Monitor access patterns
- Implement caching security headers

## 7. Service Control Policies (SCPs)

### 7.1 SCP Design

**Purpose:**
- Enforce organizational security standards
- Prevent dangerous operations across accounts
- Require encryption and MFA

**Key Features:**
- Deny public S3 bucket access
- Require MFA for production operations
- Require encryption for S3 and EBS
- Deny region outside allowed list

**Implementation:**
```json
{
  "Sid": "DenyPublicS3Access",
  "Effect": "Deny",
  "Principal": "*",
  "Action": [
    "s3:PutBucketPolicy",
    "s3:PutBucketAcl"
  ],
  "Resource": "arn:aws:s3:::*"
}
```

**Best Practices:**
- Test SCPs in non-production first
- Monitor SCP violations
- Document exceptions
- Review quarterly

## 8. Security Best Practices

### 8.1 IAM Best Practices

**Access Management:**
- Use roles instead of users for applications
- Implement temporary credentials with STS
- Rotate credentials regularly
- Audit access regularly

**Policy Management:**
- Use managed policies for common use cases
- Implement permission boundaries
- Review policies quarterly
- Use IAM Access Analyzer

**Monitoring:**
- Enable CloudTrail for all API calls
- Set up CloudWatch alarms for suspicious activity
- Review access logs regularly
- Implement automated response

### 8.2 Certificate Management

**Certificate Lifecycle:**
- Use ACM for automatic renewal
- Enable certificate transparency logging
- Rotate certificates 30 days before expiration
- Monitor certificate health

**Security Controls:**
- Use DNS validation
- Limit certificate domains
- Enable MFA for critical operations
- Audit certificate changes

### 8.3 Monitoring and Alerting

**CloudWatch Alarms:**
- Alert on IAM role assumptions
- Alert on certificate changes
- Alert on DNS modifications
- Alert on S3 access patterns

**CloudTrail Integration:**
- Enable CloudTrail for all regions
- Log all IAM operations
- Log all Amplify operations
- Log all CloudFront operations

**Automated Response:**
- Automatically disable compromised credentials
- Alert security team for suspicious activity
- Implement automated remediation
- Document incident response procedures

## 9. Implementation Checklist

### 9.1 Pre-Implementation
- [ ] Identify all required resources and ARNs
- [ ] Define session duration requirements
- [ ] Document exception processes
- [ ] Plan for monitoring and alerting

### 9.2 Implementation
- [ ] Create IAM policies with least privilege
- [ ] Apply permission boundaries
- [ ] Configure S3 bucket policies
- [ ] Implement SCPs (if applicable)

### 9.3 Post-Implementation
- [ ] Test policies in non-production
- [ ] Monitor for access issues
- [ ] Review and adjust policies
- [ ] Document all changes

## 10. Maintenance and Review

### 10.1 Weekly Tasks
- Review CloudTrail logs for unusual activity
- Check for unused IAM roles and policies
- Verify permission boundary compliance

### 10.2 Monthly Tasks
- Conduct access reviews
- Audit policy attachments
- Review CloudWatch alarms
- Update security configurations

### 10.3 Quarterly Tasks
- Perform penetration testing
- Review and update IAM policies
- Conduct security awareness training
- Update incident response procedures

## 11. Common Mistakes to Avoid

### 11.1 Overly Permissive Policies
- Using wildcards (`*`) in resource ARNs
- Granting full access to services
- Not using conditions for access control

### 11.2 Poor Policy Management
- Not versioning policies
- Not testing changes in non-production
- Not documenting policy changes

### 11.3 Monitoring Gaps
- Not enabling CloudTrail
- Not setting up CloudWatch alarms
- Not reviewing logs regularly

## 12. Additional Resources

- [AWS IAM Best Practices](https://docs.aws.amazon.com/IAM/latest/UserGuide/best-practices.html)
- [AWS Security Best Practices](https://docs.aws.amazon.com/security/latest/developer-guide/best-practices.html)
- [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
- [AWS IAM Access Analyzer](https://aws.amazon.com/iam/access-analyzer/)

## 13. Contact

For security concerns or policy questions:
- Security Team: security@example.com
- Infrastructure Team: infrastructure@example.com
- Emergency: +1-555-911