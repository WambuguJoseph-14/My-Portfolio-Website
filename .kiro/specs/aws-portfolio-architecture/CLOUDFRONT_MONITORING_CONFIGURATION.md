# CloudFront Monitoring Configuration Guide

## 1. Overview

This guide provides comprehensive monitoring configuration for AWS CloudFront distribution serving Joseph Wambugu's portfolio website.

## 2. CloudWatch Metrics

### 2.1 Key Metrics to Monitor

#### Request Metrics

| Metric | Unit | Description |
|--------|------|-------------|
| Requests | Count | Total number of requests to the distribution |
| 4xxErrorRate | Percent | Percentage of 4xx client errors |
| 5xxErrorRate | Percent | Percentage of 5xx server errors |
| TotalErrorRate | Percent | Overall error rate |
| BytesDownloaded | Bytes | Total bytes downloaded |
| BytesUploaded | Bytes | Total bytes uploaded |

#### Performance Metrics

| Metric | Unit | Description |
|--------|------|-------------|
| Latency | Milliseconds | Time to first byte (TTFB) |
| 5xxError | Count | Server errors |
| 4xxError | Count | Client errors |
| 403Error | Count | Forbidden errors |
| 404Error | Count | Not found errors |
| 5xxErrorRate | Percent | Server error rate |

#### Cache Metrics

| Metric | Unit | Description |
|--------|------|-------------|
| CacheHitRate | Percent | Percentage of requests served from cache |
| CacheHits | Count | Number of cache hits |
| CacheMisses | Count | Number of cache misses |

### 2.2 Metric Thresholds

| Metric | Warning | Critical | Action |
|--------|---------|----------|--------|
| 4xxErrorRate | >1% | >5% | Investigate client errors |
| 5xxErrorRate | >0.1% | >1% | Investigate server errors |
| Latency (p95) | >200ms | >500ms | Investigate performance |
| CacheHitRate | <80% | <60% | Review cache settings |
| TotalErrorRate | >1% | >5% | Investigate errors |

## 3. CloudWatch Alarms

### 3.1 Error Rate Alarms

```terraform
# 4xx Error Rate Alarm
resource "aws_cloudwatch_metric_alarm" "cloudfront_4xx_error_rate" {
  alarm_name          = "portfolio-cloudfront-4xx-error-rate"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "4xxErrorRate"
  namespace           = "AWS/CloudFront"
  period              = 300
  statistic           = "Average"
  threshold           = 1
  alarm_description   = "This metric monitors 4xx error rate for CloudFront"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]

  dimensions = {
    DistributionId = aws_cloudfront_distribution.portfolio.id
    Region         = "Global"
  }
}

# 5xx Error Rate Alarm
resource "aws_cloudwatch_metric_alarm" "cloudfront_5xx_error_rate" {
  alarm_name          = "portfolio-cloudfront-5xx-error-rate"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "5xxErrorRate"
  namespace           = "AWS/CloudFront"
  period              = 300
  statistic           = "Average"
  threshold           = 0.1
  alarm_description   = "This metric monitors 5xx error rate for CloudFront"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]

  dimensions = {
    DistributionId = aws_cloudfront_distribution.portfolio.id
    Region         = "Global"
  }
}

# Latency Alarm
resource "aws_cloudwatch_metric_alarm" "cloudfront_latency" {
  alarm_name          = "portfolio-cloudfront-latency"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "Latency"
  namespace           = "AWS/CloudFront"
  period              = 300
  statistic           = "p95"
  threshold           = 200
  alarm_description   = "This metric monitors p95 latency for CloudFront"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]

  dimensions = {
    DistributionId = aws_cloudfront_distribution.portfolio.id
    Region         = "Global"
  }
}
```

### 3.2 Cache Performance Alarms

```terraform
# Cache Hit Rate Alarm
resource "aws_cloudwatch_metric_alarm" "cloudfront_cache_hit_rate" {
  alarm_name          = "portfolio-cloudfront-cache-hit-rate"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CacheHitRate"
  namespace           = "AWS/CloudFront"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "This metric monitors cache hit rate for CloudFront"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]

  dimensions = {
    DistributionId = aws_cloudfront_distribution.portfolio.id
    Region         = "Global"
  }
}

# Cache Miss Alarm
resource "aws_cloudwatch_metric_alarm" "cloudfront_cache_miss" {
  alarm_name          = "portfolio-cloudfront-cache-miss"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CacheMisses"
  namespace           = "AWS/CloudFront"
  period              = 300
  statistic           = "Sum"
  threshold           = 1000
  alarm_description   = "This metric monitors cache misses for CloudFront"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]

  dimensions = {
    DistributionId = aws_cloudfront_distribution.portfolio.id
    Region         = "Global"
  }
}
```

### 3.3 Traffic Spike Alarms

```terraform
# Request Count Alarm
resource "aws_cloudwatch_metric_alarm" "cloudfront_request_count" {
  alarm_name          = "portfolio-cloudfront-request-count"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "Requests"
  namespace           = "AWS/CloudFront"
  period              = 300
  statistic           = "Sum"
  threshold           = 10000
  alarm_description   = "This metric monitors request count for CloudFront"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]

  dimensions = {
    DistributionId = aws_cloudfront_distribution.portfolio.id
    Region         = "Global"
  }
}

# Bandwidth Usage Alarm
resource "aws_cloudwatch_metric_alarm" "cloudfront_bandwidth" {
  alarm_name          = "portfolio-cloudfront-bandwidth"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "BytesDownloaded"
  namespace           = "AWS/CloudFront"
  period              = 3600
  statistic           = "Sum"
  threshold           = 10737418240  # 10 GB
  alarm_description   = "This metric monitors bandwidth usage for CloudFront"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]

  dimensions = {
    DistributionId = aws_cloudfront_distribution.portfolio.id
    Region         = "Global"
  }
}
```

## 4. SNS Topics for Alerts

```terraform
# SNS Topic for alerts
resource "aws_sns_topic" "alerts" {
  name = "portfolio-cloudfront-alerts"
  tags = var.tags
}

# SNS Topic Subscription (Email)
resource "aws_sns_topic_subscription" "email_alerts" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = "alerts@example.com"  # Replace with your email
}

# SNS Topic Subscription (Lambda for automated responses)
resource "aws_sns_topic_subscription" "lambda_alerts" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.alert_handler.arn
}
```

## 5. CloudWatch Dashboards

### 5.1 CloudFront Dashboard

```terraform
resource "aws_cloudwatch_dashboard" "cloudfront_dashboard" {
  dashboard_name = "portfolio-cloudfront-dashboard"
  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric",
        x      = 0,
        y      = 0,
        width  = 12,
        height = 6,
        properties = {
          metrics = [
            ["AWS/CloudFront", "Requests", "DistributionId", aws_cloudfront_distribution.portfolio.id, { region = "Global" }],
            [".", "4xxErrorRate", ".", ".", { stat = "Average", label = "4xx Error Rate" }],
            [".", "5xxErrorRate", ".", ".", { stat = "Average", label = "5xx Error Rate" }]
          ]
          view  = "timeSeries"
          stack = false
          period = 300
          title  = "Request Count and Error Rates"
        }
      },
      {
        type   = "metric",
        x      = 12,
        y      = 0,
        width  = 12,
        height = 6,
        properties = {
          metrics = [
            ["AWS/CloudFront", "Latency", "DistributionId", aws_cloudfront_distribution.portfolio.id, { stat = "p95", label = "p95 Latency" }],
            [".", "Latency", ".", ".", { stat = "p99", label = "p99 Latency" }]
          ]
          view  = "timeSeries"
          stack = false
          period = 300
          title  = "Latency Percentiles"
        }
      },
      {
        type   = "metric",
        x      = 0,
        y      = 6,
        width  = 12,
        height = 6,
        properties = {
          metrics = [
            ["AWS/CloudFront", "CacheHitRate", "DistributionId", aws_cloudfront_distribution.portfolio.id, { stat = "Average", label = "Cache Hit Rate" }],
            [".", "CacheHits", ".", ".", { stat = "Sum", label = "Cache Hits" }],
            [".", "CacheMisses", ".", ".", { stat = "Sum", label = "Cache Misses" }]
          ]
          view  = "timeSeries"
          stack = false
          period = 300
          title  = "Cache Performance"
        }
      },
      {
        type   = "metric",
        x      = 12,
        y      = 6,
        width  = 12,
        height = 6,
        properties = {
          metrics = [
            ["AWS/CloudFront", "BytesDownloaded", "DistributionId", aws_cloudfront_distribution.portfolio.id, { stat = "Sum", label = "Bytes Downloaded" }],
            [".", "BytesUploaded", ".", ".", { stat = "Sum", label = "Bytes Uploaded" }]
          ]
          view  = "timeSeries"
          stack = false
          period = 3600
          title  = "Bandwidth Usage"
        }
      },
      {
        type   = "log",
        x      = 0,
        y      = 12,
        width  = 24,
        height = 6,
        properties = {
          logGroupNames = [aws_cloudwatch_log_group.cloudfront_logs.name]
          view         = "table"
          title        = "Recent CloudFront Logs"
        }
      }
    ]
  })
}
```

## 6. Real-Time Monitoring

### 6.1 Real-Time Log Streaming

```terraform
# CloudWatch Logs insights query for real-time monitoring
resource "aws_cloudwatch_logs_query_definition" "cloudfront_realtime" {
  name           = "portfolio-cloudfront-realtime"
  log_group_names = [aws_cloudwatch_log_group.cloudfront_logs.name]
  query_statement = <<EOT
fields @timestamp, @message
| filter @message like /Error/
| sort @timestamp desc
| limit 20
EOT
}
```

### 6.2 Real-Time Alerts

**Configure CloudWatch Alarms**:
- Set up alarms for critical metrics
- Configure SNS notifications
- Integrate with monitoring tools (PagerDuty, Slack, etc.)

## 7. Access Log Analysis

### 7.1 Log Format

CloudFront access logs are stored in S3 with the following structure:

```
s3://portfolio-cloudfront-logs-<account-id>/cloudfront/<distribution-id>/<date>/<time>
```

### 7.2 Log Analysis Queries

```sql
-- Find top 10 most requested paths
SELECT 
  uri, 
  COUNT(*) as request_count
FROM cloudfront_logs
WHERE 
  date >= '2024-01-01'
GROUP BY uri
ORDER BY request_count DESC
LIMIT 10

-- Find top 10 client IPs
SELECT 
  client_ip, 
  COUNT(*) as request_count
FROM cloudfront_logs
WHERE 
  date >= '2024-01-01'
GROUP BY client_ip
ORDER BY request_count DESC
LIMIT 10

-- Find 4xx errors by path
SELECT 
  uri, 
  status,
  COUNT(*) as error_count
FROM cloudfront_logs
WHERE 
  date >= '2024-01-01'
  AND status >= 400
GROUP BY uri, status
ORDER BY error_count DESC
LIMIT 10

-- Find cache miss rate by path
SELECT 
  uri,
  COUNT(*) as total_requests,
  SUM(CASE WHEN cache_hit_status = 'miss' THEN 1 ELSE 0 END) as cache_misses,
  (SUM(CASE WHEN cache_hit_status = 'miss' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) as cache_miss_rate
FROM cloudfront_logs
WHERE 
  date >= '2024-01-01'
GROUP BY uri
ORDER BY cache_miss_rate DESC
LIMIT 10
```

### 7.3 Log Retention

**Recommendations**:
- Retain logs for 30 days for active monitoring
- Archive older logs to S3 Glacier for compliance
- Set up automated log rotation

## 8. Alerting Best Practices

### 8.1 Alert Severity Levels

| Severity | Description | Response Time | Notification |
|----------|-------------|---------------|--------------|
| Critical | Service outage | Immediate | SNS + PagerDuty + Slack |
| High | Performance degradation | 15 minutes | SNS + Slack |
| Medium | Warning conditions | 1 hour | SNS |
| Low | Informational | Daily | Email summary |

### 8.2 Alert Suppression

**Configure suppression windows**:
- Maintenance windows
- Known issues
- Scheduled deployments

### 8.3 Alert Escalation

**Escalation Policy**:
1. Initial alert to SNS topic
2. If no acknowledgment in 5 minutes, escalate to on-call
3. If unresolved in 30 minutes, escalate to manager

## 9. Automation

### 9.1 Automated Response

```terraform
# Lambda function for automated responses
resource "aws_lambda_function" "alert_handler" {
  function_name = "portfolio-cloudfront-alert-handler"
  handler       = "index.handler"
  runtime       = "nodejs18.x"
  role          = aws_iam_role.alert_handler.arn
  filename      = "lambda/alert_handler.zip"
}

# CloudWatch Events rule for automated responses
resource "aws_cloudwatch_event_rule" "error_rate_alert" {
  name                = "portfolio-cloudfront-error-rate-alert"
  description         = "Alert on CloudFront error rate"
  event_pattern       = jsonencode({
    "source"      = ["aws.cloudwatch"],
    "detail-type" = ["CloudWatch Alarm State Change"],
    "detail"      = {
      "state"     = ["ALARM"],
      "name"      = ["portfolio-cloudfront-5xx-error-rate"]
    }
  })
  is_enabled          = true
}

resource "aws_cloudwatch_event_target" "lambda_alert" {
  rule      = aws_cloudwatch_event_rule.error_rate_alert.name
  target_id = "SendToLambda"
  arn       = aws_lambda_function.alert_handler.arn
}
```

### 9.2 Automated Cache Invalidation

```terraform
# Lambda function for automated cache invalidation
resource "aws_lambda_function" "cache_invalidator" {
  function_name = "portfolio-cloudfront-cache-invalidator"
  handler       = "index.handler"
  runtime       = "python3.9"
  role          = aws_iam_role.cache_invalidator.arn
  filename      = "lambda/cache_invalidator.zip"
}

# CloudWatch Events rule for automated cache invalidation
resource "aws_cloudwatch_event_rule" "deployment_event" {
  name                = "portfolio-deployment-event"
  description         = "Trigger on Amplify deployment"
  event_pattern       = jsonencode({
    "source"      = ["aws.amplify"],
    "detail-type" = ["Amplify Deployment Status Change"]
  })
  is_enabled          = true
}

resource "aws_cloudwatch_event_target" "cache_invalidate" {
  rule      = aws_cloudwatch_event_rule.deployment_event.name
  target_id = "InvalidateCache"
  arn       = aws_lambda_function.cache_invalidator.arn
}
```

## 10. Quick Reference

### Key CloudWatch Metrics

| Metric | Unit | Threshold |
|--------|------|-----------|
| Requests | Count | Monitor for traffic patterns |
| 4xxErrorRate | Percent | Alert >1% |
| 5xxErrorRate | Percent | Alert >0.1% |
| Latency (p95) | Milliseconds | Alert >200ms |
| CacheHitRate | Percent | Alert <80% |

### SNS Topics

| Topic | Purpose | Endpoint |
|-------|---------|----------|
| portfolio-cloudfront-alerts | Critical alerts | SNS subscription |

### CloudWatch Dashboards

| Dashboard | Purpose |
|-----------|---------|
| portfolio-cloudfront-dashboard | Real-time CloudFront monitoring |

### Log Groups

| Log Group | Retention | Purpose |
|-----------|-----------|---------|
| /aws/cloudfront/portfolio/logs | 30 days | CloudFront access logs |

### Lambda Functions

| Function | Purpose |
|----------|---------|
| portfolio-cloudfront-alert-handler | Automated alert response |
| portfolio-cloudfront-cache-invalidator | Automated cache invalidation |

## 11. Maintenance

### 11.1 Regular Tasks

**Daily**:
- Review CloudWatch alarms
- Check error rates
- Monitor latency

**Weekly**:
- Review cache hit rates
- Analyze traffic patterns
- Check bandwidth usage

**Monthly**:
- Review and update alarm thresholds
- Analyze log patterns
- Optimize cache settings

### 11.2 Maintenance Windows

**Schedule**:
- Monthly maintenance window
- During low-traffic periods
- Notify stakeholders in advance

### 11.3 Documentation Updates

**Update when**:
- Changes to monitoring thresholds
- New alert types added
- Dashboard configurations modified