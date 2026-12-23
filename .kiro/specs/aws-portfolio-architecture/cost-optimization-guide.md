# AWS Portfolio Deployment - Cost Optimization Guide

## Cost Comparison: Single-Account vs Multi-Account

### Single-Account Architecture (Current Implementation)

| Service | Monthly Cost Estimate | Notes |
|---------|----------------------|-------|
| **AWS Amplify** | $0 - $25 | Free tier for small sites, $25/month for standard |
| **Route 53 Hosted Zone** | $0.50 | Per hosted zone per month |
| **ACM Certificates** | $0 | Free for public certificates |
| **CloudFront** | $0.085 - $0.15 | Based on data transfer and requests |
| **CloudWatch** | $0.50 | Basic monitoring free, advanced costs apply |
| **S3 (for logging)** | $0.05 - $0.10 | Minimal logging data |
| **CloudTrail** | $0 - $2.00 | Free trail, enhanced tracking costs |
| **Total (Estimated)** | **$0.63 - $27.15** | Very cost-effective for portfolio site |

### Multi-Account Architecture (Future Consideration)

| Cost Factor | Single-Account | Multi-Account | Difference |
|-------------|---------------|---------------|------------|
| **AWS Account Management** | $0 | $0 (free per account) | $0 |
| **IAM Management** | $0 | $0 | $0 |
| **Operations Overhead** | Low | High | $50-200/month (admin time) |
| **Service Quotas** | Shared | Separate per account | Varies |
| **Support Plans** | 1 plan | N plans (N=accounts) | N× cost |
| **Data Transfer** | Internal (free) | Cross-account (charged) | $0.01/GB outbound |
| **Total (Estimated)** | **$0.63 - $27.15** | **$50.63 - $200+** | +$50-173 |

### Cost Breakdown by Service

#### AWS Amplify
- **Free Tier**: First 1,000 build minutes/month, 15 GB storage
- **Standard Tier**: $25/month (unlimited build minutes, 250 GB storage)
- **Recommendation**: Use free tier for portfolio site

#### Route 53
- **Hosted Zone**: $0.50/month each
- **Recommendation**: 1 hosted zone for production

#### ACM
- **Public Certificates**: Free (up to 100 certificates per account)
- **Private Certificates**: $50/month per CA
- **Recommendation**: Use free public certificates

#### CloudFront
- **Data Transfer (first 10 TB)**: $0.085/GB
- **HTTP/HTTPS Requests (first 10 billion)**: $0.0075 per 10,000 requests
- **Recommendation**: Optimize caching to reduce requests

#### CloudWatch
- **Basic Monitoring**: Free
- **Detailed Monitoring**: $3.00/month per metric
- **Alarms**: $0.10/month per alarm
- **Dashboards**: $3.00/month per dashboard
- **Recommendation**: Use basic monitoring for portfolio site

#### S3
- **Storage (first 50 TB)**: $0.023/GB
- **Requests**: $0.0004 per 1,000 PUT requests
- **Recommendation**: Minimal logging data

#### CloudTrail
- **Standard Trail**: Free
- **Enhanced Logging**: $2.00/month per region
- **Recommendation**: Use standard trail

## Cost Optimization Strategies

### 1. Use Free Tier Services

**Leverage AWS Free Tier:**
- AWS Amplify: 1,000 build minutes/month, 15 GB storage
- ACM: Free public certificates (up to 100 per account)
- CloudTrail: Free standard trails
- Route 53: Free health checks (first 50)

### 2. Optimize Amplify Costs

**Strategies:**
- Use free tier for small portfolio sites
- Limit build minutes by reducing branch count
- Use branch-based deployments only for testing
- Disable automatic builds for feature branches

**Example:**
```bash
# Disable auto-build for feature branches
aws amplify update-branch \
  --app-id <APP_ID> \
  --branch-name feature/* \
  --no-auto-build
```

### 3. Optimize CloudFront Costs

**Strategies:**
- Increase TTL for static assets (CSS, JS, images)
- Use cache behaviors to reduce requests
- Enable compression
- Use Lambda@Edge for request optimization

**Example:**
```bash
# Configure CloudFront to cache static assets for 1 year
aws cloudfront update-distribution \
  --id <DISTRIBUTION_ID> \
  --distribution-config file://optimized-distribution.json
```

Where `optimized-distribution.json`:
```json
{
  "DefaultCacheBehavior": {
    "TargetOriginId": "s3-origin",
    "ViewerProtocolPolicy": "redirect-to-https",
    "MinTTL": 0,
    "DefaultTTL": 86400,
    "MaxTTL": 31536000,
    "ForwardedValues": {
      "QueryString": false,
      "Cookies": {"Forward": "none"}
    },
    "Compress": true,
    "LambdaFunctionAssociations": []
  }
}
```

### 4. Optimize S3 Costs

**Strategies:**
- Use S3 Intelligent-Tiering for logs
- Enable lifecycle policies
- Use S3 Glacier for long-term storage

**Example:**
```bash
# Configure S3 lifecycle policy for logs
aws s3api put-bucket-lifecycle-configuration \
  --bucket portfolio-logs-bucket \
  --lifecycle-configuration file://lifecycle-policy.json
```

### 5. Monitor and Alert on Costs

**Set up billing alerts:**
```bash
# Create billing alarm
aws cloudwatch put-metric-alarm \
  --alarm-name MonthlyCostAlert \
  --alarm-description "Alert when monthly costs exceed $50" \
  --metric-name EstimatedCharges \
  --namespace AWS/Billing \
  --statistic Maximum \
  --period 86400 \
  --threshold 50 \
  --comparison-operator GreaterThanThreshold \
  --dimensions Name=Currency,Value=USD \
  --evaluation-periods 1 \
  --alarm-actions arn:aws:sns:us-east-1:{ACCOUNT_ID}:BillingAlerts

# Get current estimated charges
aws cloudwatch get-metric-data \
  --metric-data-queries file://cost-query.json \
  --start-time $(date -d '30 days ago' +%Y-%m-%d) \
  --end-time $(date +%Y-%m-%d)
```

### 6. Tag Resources for Cost Allocation

**Tagging strategy:**
- `Project: joseph-portfolio`
- `Environment: production`
- `Owner: joseph-wambugu`
- `CostCenter: personal-website`

**Example:**
```bash
# Tag resources
aws amplify tag-resource \
  --resource-arn arn:aws:amplify:us-east-1:{ACCOUNT_ID}:apps/<APP_ID> \
  --tags Project=joseph-portfolio,Environment=production,Owner=joseph-wambugu
```

## Cost Monitoring Dashboard

### CloudWatch Dashboard for Cost Tracking

```bash
# Create cost monitoring dashboard
aws cloudwatch put-dashboard \
  --dashboard-name portfolio-cost-monitoring \
  --dashboard-body '{
    "widgets": [
      {
        "type": "metric",
        "x": 0,
        "y": 0,
        "width": 12,
        "height": 6,
        "properties": {
          "metrics": [
            ["AWS/Billing", "EstimatedCharges", "Currency", "USD"]
          ],
          "period": 86400,
          "stat": "Maximum",
          "region": "us-east-1",
          "title": "Estimated Monthly Charges"
        }
      },
      {
        "type": "metric",
        "x": 0,
        "y": 6,
        "width": 6,
        "height": 6,
        "properties": {
          "metrics": [
            ["AWS/Amplify", "DeploymentDuration", "AppId", "<APP_ID>"]
          ],
          "period": 86400,
          "stat": "Average",
          "region": "us-east-1",
          "title": "Average Deployment Duration"
        }
      },
      {
        "type": "metric",
        "x": 6,
        "y": 6,
        "width": 6,
        "height": 6,
        "properties": {
          "metrics": [
            ["AWS/CloudFront", "TotalRequestCount", "DistributionId", "<DISTRIBUTION_ID>"]
          ],
          "period": 86400,
          "stat": "Sum",
          "region": "us-east-1",
          "title": "Total Requests (Daily)"
        }
      }
    ]
  }'
```

## Cost-Saving Recommendations Summary

| Strategy | Expected Savings | Complexity |
|----------|-----------------|------------|
| Use free tier services | $0-25/month | Low |
| Optimize Amplify build minutes | $0-10/month | Medium |
| Increase CloudFront TTL | $0-5/month | Low |
| Enable S3 lifecycle policies | $0-2/month | Low |
| Tag resources for allocation | $0 | Low |
| Set up billing alerts | $0 | Low |
| Monitor and right-size | $5-20/month | Medium |
| Use Reserved Instances (if applicable) | $10-50/month | High |

**Total Potential Savings: $15-110/month**

## Cost Forecasting

### Monthly Cost Forecast

| Month | Estimated Cost | Notes |
|-------|---------------|-------|
| 1 | $0.63 - $27.15 | Initial deployment |
| 2-6 | $0.63 - $27.15 | Steady state |
| 6-12 | $0.63 - $27.15 | Scale up |
| 12+ | $0.63 - $27.15 | Mature |

### Annual Cost Projection

**Single-Account Architecture:**
- **Low Estimate**: $7.56/year
- **High Estimate**: $325.80/year
- **Most Likely**: $10-50/year

## Cost Control Measures

### 1. Budget Creation

```bash
# Create cost budget
aws budgets create-budget \
  --account-id {ACCOUNT_ID} \
  --budget file://cost-budget.json \
  --notifications-with-subscribers file://notifications.json
```

Where `cost-budget.json`:
```json
{
  "BudgetName": "PortfolioMonthlyBudget",
  "BudgetType": "COST",
  "BudgetLimit": {
    "Amount": "50",
    "Unit": "USD"
  },
  "TimeUnit": "MONTHLY",
  "CostFilters": {},
  "CostTypes": {
    "IncludeTax": true,
    "IncludeSubscription": true,
    "UseBlended": false
  }
}
```

### 2. Cost Allocation Tags

**Enable cost allocation tags:**
```bash
# List active cost allocation tags
aws costexplorer get-cost-allocation-tag-values \
  --tag-key Project
```

### 3. Cost Explorer Reports

```bash
# Get daily cost breakdown
aws ce get-cost-and-usage \
  --time-period Start=$(date -d '1 month ago' +%Y-%m-%d),End=$(date +%Y-%m-%d) \
  --granularity DAILY \
  --metrics BlendedCost UnblendedCost UsageQuantity \
  --group-by Service

# Get cost by tag
aws ce get-cost-and-usage \
  --time-period Start=$(date -d '1 month ago' +%Y-%m-%d),End=$(date +%Y-%m-%d) \
  --granularity MONTHLY \
  --metrics BlendedCost \
  --group-by Tag:Project
```

## Cost Optimization Checklist

**Pre-Deployment:**
- [ ] Use free tier services where available
- [ ] Tag all resources for cost allocation
- [ ] Set up billing alerts
- [ ] Configure cost budgets

**Post-Deployment:**
- [ ] Monitor CloudFront cache hit ratio
- [ ] Review S3 storage class usage
- [ ] Audit Amplify build minutes
- [ ] Check for unused resources
- [ ] Review monthly billing statements
- [ ] Adjust budgets as needed

**Ongoing:**
- [ ] Monthly cost review
- [ ] Quarterly optimization review
- [ ] Annual cost forecasting