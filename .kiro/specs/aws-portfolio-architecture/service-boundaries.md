# AWS Portfolio Architecture - Service Boundaries and Integrations

## 1. Service Boundary Definitions

### 1.1 Service Boundary Matrix

| Service | Automatic Management | Manual Configuration Required | Shared Responsibilities |
|---------|---------------------|------------------------------|------------------------|
| **AWS Amplify** | CloudFront distribution, SSL certificates, edge distribution, basic cache invalidation | Build settings, environment variables, custom domain mapping, branch configuration | Traffic routing to Route 53, monitoring configuration |
| **CloudFront (via Amplify)** | Global distribution, SSL termination, automatic cache invalidation, 200+ edge locations | Custom cache behaviors, origin request policies, field-level encryption, Lambda@Edge | WAF integration, custom error pages |
| **Route 53** | Hosted zone provisioning | DNS record management, traffic routing policies, health checks, DNSSEC | Alias record configuration for Amplify |
| **IAM** | None (fully manual) | Role creation, policy definition, permission boundaries, OIDC providers | Cross-service role assumptions, permission management |
| **CloudWatch** | Log group creation (auto) | Dashboard creation, alarm configuration, metric filters, alerts | Integration with other services, log retention policies |
| **ACM (via Amplify)** | Certificate creation, validation (HTTP/DNS) | Certificate renewal, custom certificate import, domain validation | Certificate attachment to CloudFront |
| **WAF (if added)** | Web ACL provisioning | Rule creation, rule group management, rate-based rules, bot control | Association with CloudFront distribution |
| **GitHub** | Repository hosting, CI/CD triggers | Webhook configuration, branch protection, environment variables | OIDC configuration for Amplify |

### 1.2 Single Points of Failure to Avoid

| Potential SPOF | Risk Level | Mitigation Strategy |
|---------------|------------|-------------------|
| **Single Route 53 Hosted Zone** | Medium | Maintain two hosted zones (production + staging) |
| **Amplify Deployment Failure** | Low | Enable rollback capability, use branch-based deployments |
| **CloudFront Cache Invalidation** | Low | Implement stale-while-revalidate, use cache purge patterns |
| **Route 53 DNS Resolution** | Low | Use multiple DNS providers for failover |
| **IAM Credential Exposure** | High | Use OIDC, rotate credentials, implement least-privilege |

### 1.3 Service Boundary Clarification

#### AWS Amplify Automatic Features (No Configuration Required)
1. **CloudFront Distribution**
   - Automatic creation on first deployment
   - Global edge network replication
   - Automatic SSL certificate binding
   - Basic cache rules (30-day default)

2. **TLS/SSL Management**
   - ACM certificate request
   - DNS-based validation ( Route 53 auto-validation if same account)
   - Certificate renewal

3. **Edge Distribution**
   - Automatic replication to 200+ edge locations
   - Geolocation-based routing
   - Automatic failover between edge locations

4. **Basic Monitoring**
   - Amplify console metrics
   - Build duration, deployment status
   - Basic error tracking

#### Explicit Configuration Required

| Component | Configuration Task | Estimated Time |
|-----------|-------------------|---------------|
| IAM Roles | Create roles, attach policies | 15 minutes |
| Route 53 Hosted Zones | Create zones, configure records | 10 minutes |
| CloudWatch Dashboards | Create custom dashboards | 30 minutes |
| CloudWatch Alarms | Configure alert thresholds | 20 minutes |
| WAF Rules | Create OWASP ruleset | 1 hour |
| Backend Services | ALB, ASG, target groups | 2-4 hours |

### 1.4 Shared Responsibilities Matrix

| Responsibility | AWS Amplify | Developer | Route 53 | CloudWatch |
|--------------|-------------|-----------|----------|------------|
| SSL Certificate | ✅ Provision | ⚠️ Configure domain | ⚠️ Validate DNS | ⚠️ Monitor expiration |
| CDN Distribution | ✅ Global | ⚠️ Custom cache rules | ⚠️ Alias records | ⚠️ Monitoring |
| Traffic Routing | ⚠️ Default only | ✅ Route 53 config | ✅ DNS records | ⚠️ Health checks |
| Logging | ✅ Basic | ⚠️ Log groups | ⚠️ Query logs | ✅ Detailed logs |
| Security | ⚠️ Basic | ✅ IAM/WAF | ⚠️ DNSSEC | ✅ CloudTrail |
| Cost Management | ⚠️ Usage data | ✅ Budget setup | ⚠️ Monitor queries | ✅ Detailed reports |

## 2. Integration Patterns

### 2.1 GitHub ↔ Amplify Integration

#### Authentication Method: OIDC (OpenID Connect)
```
GitHub Repository
    ↓ (Webhook triggers on push)
Amplify Build Service
    ↓ (OIDC token exchange)
IAM Role Assumption (amplify-oidc-role)
    ↓ (Assumed role permissions)
AWS Services (S3, CloudFront, etc.)
```

#### Configuration Steps:
1. **Create OIDC Provider in IAM**
   - URL: `https://token.actions.githubusercontent.com`
   - Client ID: `sts.amazonaws.com`
   - Issuer: `https://token.actions.githubusercontent.com`

2. **Create IAM Role for OIDC**
   ```json
   {
     "Version": "2012-10-17",
     "Statement": [
       {
         "Effect": "Allow",
         "Principal": {
           "Federated": "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
         },
         "Action": "sts:AssumeRoleWithOIDC",
         "Condition": {
           "StringEquals": {
             "token.actions.githubusercontent.com:sub": "repo:WambuguJoseph-14/My-Portfolio-Website:ref:refs/heads/main"
           }
         }
       }
     ]
   }
   ```

3. **Configure Amplify App**
   - Connect repository: `WambuguJoseph-14/My-Portfolio-Website`
   - Branch: `main` (production), `staging` (pre-production)
   - IAM role: `amplify-oidc-role`

4. **GitHub Webhook Configuration**
   - Trigger: Push events
   - Content type: `application/json`
   - Secret: `amplify-deployment-secret`

### 2.2 Route 53 ↔ CloudFront Integration

#### DNS Record Types:
| Record Type | Purpose | Configuration |
|-------------|---------|--------------|
| **A Record (Alias)** | Primary domain routing | Alias to CloudFront distribution |
| **CNAME** | Subdomain routing | Points to CloudFront distribution domain |
| **AAAA Record (Alias)** | IPv6 routing | Alias to CloudFront distribution |

#### Configuration Example:
```
josephwambugu.com.    IN A    ALIAS d1234567890.cloudfront.net.
www.josephwambugu.com. IN CNAME josephwambugu.com.
staging.josephwambugu.com. IN CNAME d1234567890.cloudfront.net.
```

### 2.3 CloudWatch ↔ Amplify Integration

#### Log Flow:
```
CloudFront Access Logs → S3 Bucket
    ↓ (periodic upload)
CloudWatch Logs (via subscription filter)
    ↓ (pattern matching)
CloudWatch Alarms
```

#### Key Metrics to Monitor:
| Metric | Source | Threshold | Alert Type |
|--------|--------|-----------|------------|
| `4xxErrorRate` | CloudFront | >1% | Critical |
| `5xxErrorRate` | CloudFront | >0.1% | Critical |
| `LatencyP95` | CloudFront | >200ms | Warning |
| `Bandwidth` | CloudFront | >80% limit | Warning |
| `DeploymentCount` | Amplify | >0 failures | Critical |
| `BuildDuration` | Amplify | >300s | Warning |

#### Log Groups to Configure:
- `/aws/amplify/{app-name}/deployments`
- `/aws/cloudfront/{distribution-id}`
- `/aws/amplify/{app-name}/branches`

### 2.4 IAM ↔ All Services Integration

#### IAM Role Structure:
```
├── AmplifyDeployRole (OIDC-based)
│   ├── amplify:CreateDeployment
│   ├── s3:PutObject
│   ├── cloudfront:CreateInvalidation
│   └── iam:PassRole
│
├── CloudFrontReadOnlyRole
│   ├── cloudfront:GetDistribution
│   ├── cloudfront:ListDistributions
│   └── cloudfront:GetInvalidation
│
├── Route53ResolverRole
│   ├── route53:ListHostedZones
│   ├── route53:ChangeResourceRecordSets
│   └── route53:GetChange
│
└── CloudWatchLogRole
    ├── logs:CreateLogGroup
    ├── logs:PutLogEvents
    └── logs:PutMetricFilter
```

## 3. Data Flow Definitions

### 3.1 Deployment Flow (GitHub → Amplify → CloudFront → Route 53)

```
1. Developer pushes code to GitHub
   ↓
2. GitHub webhook triggers Amplify build
   - Event: push to main/staging branch
   - Payload: commit SHA, branch name, repository info
   ↓
3. Amplify Build Service
   - Pulls code from repository
   - Runs build commands: npm install, npm run build
   - Uploads artifacts to S3 (managed by Amplify)
   ↓
4. CloudFront Distribution Update
   - New objects uploaded to edge locations
   - Cache invalidation triggered (if explicit)
   - SSL certificate validation (if new domain)
   ↓
5. Route 53 Traffic Routing
   - A record resolves to CloudFront distribution
   - User request routed to nearest edge location
   ↓
6. CloudFront Serves Content
   - Edge location serves cached content
   - Cache miss: fetches from origin (S3)
   ↓
7. CloudWatch Logs
   - Access logs written to S3
   - Subscription filter sends to CloudWatch Logs
   - Metrics extracted and alarms evaluated
```

### 3.2 Authentication Flow (GitHub OIDC → IAM → Amplify)

```
1. Developer triggers deployment via GitHub Actions
   ↓
2. GitHub Actions requests OIDC token
   - Token includes: repo name, branch, SHA
   - Token signed by GitHub's private key
   ↓
3. Amplify receives OIDC token
   - Validates token signature with GitHub public key
   - Verifies subject claim matches allowed repo/branch
   ↓
4. IAM OIDC Provider validates token
   - Checks issuer: token.actions.githubusercontent.com
   - Checks audience: sts.amazonaws.com
   - Validates expiration
   ↓
5. IAM Assuming Role
   - Returns temporary credentials (1 hour TTL)
   - Credentials scoped to OIDC condition
   ↓
6. Amplify uses credentials
   - Deploys to S3
   - Creates CloudFront invalidation
   - Updates distribution configuration
```

### 3.3 Monitoring Flow (CloudFront Logs → CloudWatch → Alarms)

```
1. CloudFront Access Logs
   - Generated for every request
   - Includes: IP, timestamp, status code, bytes, user agent
   - Written to S3 bucket (default: `cloudfront-logs-{account}`)
   ↓
2. CloudWatch Logs Subscription Filter
   - Pattern: `{ $.status = 4xx || $.status = 5xx }`
   - Filters error logs and sends to CloudWatch Logs
   ↓
3. CloudWatch Logs Processing
   - Error logs stored in `/aws/cloudfront/{distribution-id}`
   - Custom metrics extracted via metric filters
   ↓
4. CloudWatch Alarms
   - 4xxErrorRate alarm: triggers if >1% for 5 minutes
   - 5xxErrorRate alarm: triggers if >0.1% for 5 minutes
   - LatencyP95 alarm: triggers if >200ms for 10 minutes
   ↓
5. Notification
   - SNS topic publish
   - Email/SMS notification
   - Lambda invocation (for auto-remediation)
```

### 3.4 Cache Invalidation Flow

```
1. Amplify deployment completes
   ↓
2. CloudFront automatically invalidates cache
   - Default behavior: invalidates all paths
   - Alternative: custom invalidation patterns
   ↓
3. Edge locations clear cached objects
   - Objects marked as stale
   ↓
4. Next request triggers origin fetch
   - Objects re-cached with new content
   ↓
5. Subsequent requests served from edge
   - TTL-based cache expiration
```

## 4. Integration Matrix

| Integration Point | Source Service | Target Service | Authentication Method | Data Flow | Status |
|-------------------|----------------|----------------|----------------------|-----------|--------|
| **Repository Trigger** | GitHub | Amplify | Webhook (HMAC) | Push event → Build trigger | ✅ Configured |
| **OIDC Auth** | GitHub Actions | IAM | OIDC Token | Token exchange → Credentials | ✅ Configured |
| **Deployment** | Amplify | S3 | IAM Role (Assumed) | Artifacts → Object storage | ✅ Automatic |
| **Cache Invalidation** | Amplify | CloudFront | IAM Role (Assumed) | Invalidate request → Edge clear | ✅ Automatic |
| **Domain Routing** | Route 53 | CloudFront | DNS Query | A record → Distribution | ✅ Configured |
| **SSL Management** | ACM | CloudFront | IAM Role | Certificate → Distribution | ✅ Automatic |
| **Log Collection** | CloudFront | S3 | IAM Role | Logs → Object storage | ✅ Automatic |
| **Log Processing** | S3 | CloudWatch | Subscription Filter | Filter pattern → Logs | ✅ Configured |
| **Monitoring** | CloudWatch | SNS | IAM Role | Alarm trigger → Notification | ✅ Configured |
| **WAF Protection** | WAF | CloudFront | IAM Role | Rule evaluation → Request block | ⚠️ Optional |
| **Backend API** | API Gateway | Lambda | IAM Role | HTTP request → Function | ⚠️ Optional |

## 5. Failure Scenarios and Recovery

### 5.1 GitHub Webhook Failure

#### Failure Scenario:
- Webhook delivery fails due to network issues
- Webhook secret mismatch
- Webhook URL expired

#### Impact:
- New commits not triggering deployments
- Manual deployment required

#### Recovery Procedures:
1. **Check Webhook Status**
   ```bash
   aws amplify list-webhooks --app-id <app-id>
   ```

2. **Recreate Webhook**
   - Delete existing webhook
   - Create new webhook in Amplify console
   - Update webhook URL in GitHub repository settings

3. **Manual Deployment**
   - Push to `amplify/main` branch for immediate deployment
   - Use AWS CLI to start deployment:
     ```bash
     aws amplify start-deployment \
       --app-id <app-id> \
       --branch-name main \
       --commit-id <commit-sha>
     ```

4. **Prevention**
   - Set up CloudWatch alarm for webhook failures
   - Configure retry policy (default: 3 retries with exponential backoff)

### 5.2 Route 53 DNS Resolution Failure

#### Failure Scenario:
- Hosted zone deleted accidentally
- DNS records corrupted
- Route 53 service disruption

#### Impact:
- Domain not resolving to website
- Traffic cannot reach application

#### Recovery Procedures:
1. **Check Hosted Zone Status**
   ```bash
   aws route53 list-hosted-zones
   ```

2. **Restore DNS Records**
   - Export backup (if available):
     ```bash
     aws route53 list-resource-record-sets --hosted-zone-id <zone-id>
     ```
   - Recreate records manually or via IaC

3. **Check CloudFront Distribution**
   - Verify distribution is active
   - Check domain alias configuration

4. **Verify DNS Propagation**
   ```bash
   dig josephwambugu.com
   nslookup josephwambugu.com
   ```

5. **Prevention**
   - Enable Route 53 Hosted Zone logging
   - Use Infrastructure as Code for DNS records
   - Configure multi-region DNS failover

### 5.3 CloudFront Cache Invalidation Failure

#### Failure Scenario:
- InvalidationToken invalid
- Invalidation rate limit exceeded
- Edge locations not clearing cache

#### Impact:
- Stale content served to users
- New deployments not visible

#### Recovery Procedures:
1. **Check Invalidation Status**
   ```bash
   aws cloudfront list-invalidations --distribution-id <distribution-id>
   ```

2. **Create New Invalidation**
   ```bash
   aws cloudfront create-invalidation \
     --distribution-id <distribution-id> \
     --paths "/*"
   ```

3. **Alternative: Cache TTL Adjustment**
   - Lower default TTL for faster auto-expiry
   - Use cache headers: `Cache-Control: max-age=0`

4. **Prevention**
   - Implement staged deployments
   - Use versioned filenames for assets
   - Monitor invalidation rate limits

### 5.4 IAM Role Permission Failure

#### Failure Scenario:
- Role permissions too restrictive
- Role trust policy incorrect
- OIDC provider configuration wrong

#### Impact:
- Deployment fails with permission errors
- Services cannot assume roles

#### Recovery Procedures:
1. **Check Role Permissions**
   ```bash
   aws iam get-role-policy --role-name amplify-oidc-role --policy-name deployment-policy
   ```

2. **Verify Trust Policy**
   ```bash
   aws iam get-role --role-name amplify-oidc-role --query 'Role.AssumeRolePolicyDocument'
   ```

3. **Test OIDC Connection**
   - Check GitHub Actions logs for OIDC errors
   - Verify issuer and subject conditions

4. **Update Role**
   - Add missing permissions to role
   - Fix trust policy conditions
   - Test with minimal changes first

5. **Prevention**
   - Use least-privilege policies
   - Test OIDC configuration before production
   - Implement permission boundaries

### 5.5 Amplify Build Failure

#### Failure Scenario:
- Build script errors
- Dependency installation fails
- Build timeout

#### Impact:
- Deployment not completed
- Previous version continues serving

#### Recovery Procedures:
1. **Check Build Logs**
   ```bash
   aws amplify get-job --app-id <app-id> --branch-name main --job-id <job-id>
   ```

2. **Review Build Settings**
   - Verify build commands
   - Check environment variables
   - Confirm branch configuration

3. **Debug Locally**
   - Replicate build environment
   - Test build commands locally

4. **Contact AWS Support**
   - If issue persists, AWS may need to investigate

5. **Prevention**
   - Implement build verification in CI
   - Use consistent build environment
   - Set appropriate timeout values

## 6. Implementation Recommendations

### 6.1 Phase 1: Core Integration (Priority: High)
1. **GitHub ↔ Amplify OIDC Configuration**
   - Set up OIDC provider
   - Create IAM role with OIDC conditions
   - Configure GitHub webhook

2. **Route 53 ↔ CloudFront Configuration**
   - Create hosted zones
   - Configure A records
   - Test DNS resolution

### 6.2 Phase 2: Monitoring Setup (Priority: High)
3. **CloudWatch Integration**
   - Create log groups
   - Configure alarms
   - Set up dashboards

### 6.3 Phase 3: Advanced Features (Priority: Medium)
4. **WAF Configuration** (if needed)
5. **Backend Services** (if needed)
6. **Advanced Monitoring** (synthetic checks, RUM)

### 6.4 Phase 4: Documentation (Priority: Medium)
7. **Create Runbooks**
8. **Document Recovery Procedures**
9. **Cost Optimization Review**

## 7. Conclusion

This document provides comprehensive service boundary definitions and integration patterns for the AWS Portfolio Architecture. The key takeaways are:

✅ **Amplify handles 80% automatically** - CloudFront, SSL, edge distribution
⚠️ **20% requires manual configuration** - IAM, Route 53, CloudWatch, WAF
🔄 **Clear data flows** - Deployment, auth, monitoring, cache invalidation
🛡️ **Failure recovery** - Procedures for 5 critical failure scenarios

All integration points are documented with authentication methods, data flows, and status. This enables confident implementation of the AWS infrastructure for Joseph Wambugu's portfolio website.