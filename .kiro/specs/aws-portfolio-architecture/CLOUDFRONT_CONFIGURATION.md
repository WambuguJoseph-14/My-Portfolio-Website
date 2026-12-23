# AWS Amplify CloudFront Configuration Guide

## 1. Amplify Automatic CloudFront Configuration

### 1.1 Default Behavior

AWS Amplify automatically provisions and manages CloudFront distributions with the following defaults:

#### Cache Behavior Defaults
- **Default TTL**: 0 seconds (no caching for default behavior)
- **Max TTL**: 31536000 seconds (1 year)
- **Minimum TTL**: 0 seconds
- **Cached HTTP Methods**: GET, HEAD
- **Forwarded Headers**: None (Cache-Control, Expires, and Cache-Control headers)
- **Query String Caching**: Cache based on all query string parameters
- **Cookie Caching**: Do not cache cookies

#### SSL/TLS Configuration
- **Certificate**: AWS Certificate Manager (ACM) certificate
- **SSL Protocol**: TLS 1.2 or higher
- **Cipher Suite**: Modern cipher suites
- **HTTP Version**: HTTP/2 and HTTP/3 (QUIC)

#### Performance Settings
- **Compression**: Auto-compression for text-based assets (HTML, CSS, JS, JSON)
- **Origin Protocol Policy**: HTTPS only
- **Origin Read Timeout**: 30 seconds
- **Origin Keep-Alive Timeout**: 5 seconds

#### Edge Location Distribution
- **Global Coverage**: 200+ edge locations worldwide
- **Automatic Replication**: Content replicated to nearest edge locations
- **Geographic Availability**: All major global regions

#### Security Defaults
- **HTTP to HTTPS**: Automatic redirect
- **TLS 1.3**: Supported (if client supports it)
- **Field-Level Encryption**: Not enabled by default

---

## 2. CloudFront Customization Configuration

### 2.1 Custom Cache Behaviors

#### File Type-Based Caching

| File Type | Path Pattern | TTL | Compression | Query String |
|-----------|--------------|-----|-------------|--------------|
| Static Assets | /assets/*, /images/* | 1 year (31536000s) | Enable | Do not cache |
| Application Files | /index.html, /static/* | 24 hours (86400s) | Enable | Specific parameters |
| Fallback (Default) | * | 0 seconds | Enable | Do not cache |

### 2.2 Custom Error Pages

| Error Code | Error Caching TTL | Custom Error Page | HTTP Response |
|------------|-------------------|-------------------|---------------|
| 404 | 300 seconds | /error-404.html | 404 |
| 5xx | 0 seconds | None | 5xx |
| 403 | 300 seconds | /error-403.html | 403 |

### 2.3 Real-Time Log Subscriptions

**Log Format**:
- Access logs: JSON format
- Real-time metrics: Enhanced monitoring
- Log destination: S3 bucket + CloudWatch Logs

**Log Fields**:
- timestamp, client_ip, country, method, url, response_status, bytes, user_agent, referer, edge_location, cache_hit_status

### 2.4 Field-Level Encryption

**Recommendation**: Enable for portfolios with form submissions.

**Configuration**:
- Enable field-level encryption
- Create field-level encryption configuration
- Specify fields to encrypt (email, phone, message content)

---

## 3. Optimized CloudFront Settings

### 3.1 TTL Recommendations

| Asset Type | TTL | Cache-Control Header |
|------------|-----|---------------------|
| Static Assets (images, fonts) | 1 year | `public, max-age=31536000, immutable` |
| CSS/JS Files | 24 hours | `public, max-age=86400` |
| HTML Files | 0 seconds | `no-cache` |
| API Responses | 5 minutes | `public, max-age=300` |

### 3.2 HTTP Methods

**Cached Methods**: GET, HEAD (standard for static sites)

**Cache Behavior**: 
- GET: Cached
- HEAD: Cached
- POST: Not cached (use for forms)
- PUT/DELETE: Not cached

### 3.3 Query String and Header Forwarding

**For Static Assets**: Do not forward query strings

**For Dynamic Content**: Forward specific query parameters

```hcl
# Example: Forward analytics parameters
query_string_policy = {
  query_strings = {
    type = "whitelist"
    values = ["utm_source", "utm_medium", "utm_campaign"]
  }
}
```

### 3.4 Compression Settings

**Enabled Content Types**:
- text/html
- text/css
- text/javascript
- application/javascript
- application/json
- text/plain
- text/xml
- application/xml

**Compression Level**: Gzip (default)

---

## 4. CloudFront Security Configuration

### 4.1 WAF Integration

**Web ACL Rules**:
- SQL injection protection
- XSS protection
- Rate-based rules
- Geographic restrictions
- Bot control

### 4.2 Security Headers

**Default Headers**:
```
Strict-Transport-Security: max-age=31536000; includeSubDomains
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
X-XSS-Protection: 1; mode=block
Content-Security-Policy: default-src 'self'
Referrer-Policy: strict-origin-when-cross-origin
```

### 4.3 Bot Control

**Configuration**:
- Enable AWS Bot Control
- Block known malicious bots
- Allow search engines (Google, Bing)
- Configure rate-based rules

### 4.4 Geographic Restrictions

**Recommendation**: Enable based on traffic patterns

```hcl
geo_restriction = {
  restriction_type = "whitelist"  # or "blacklist"
  locations = ["US", "CA", "GB", "DE", "AU"]  # Key markets
}
```

---

## 5. Performance Optimization

### 5.1 Caching Strategy

**Static Assets**: Long TTL, immutable
**Dynamic Content**: Short TTL or no caching
**API Responses**: Configurable TTL based on data freshness

### 5.2 Compression Optimization

**Gzip Level**: Default (optimal balance)
**Brotli**: Enable if client supports (modern browsers)

### 5.3 Origin Configuration

**Origin Protocol Policy**: HTTPS only
**Origin Path**: Empty (or specify if needed)
**Origin Keep-Alive**: 10 seconds
**Origin Read Timeout**: 30 seconds

---

## 6. Monitoring Configuration

### 6.1 CloudWatch Metrics

**Key Metrics**:
- `Requests` (count of requests)
- `4xxErrorRate` (client errors)
- `5xxErrorRate` (server errors)
- `BytesDownloaded` (bandwidth)
- `BytesUploaded` (upload bandwidth)
- `TotalErrorRate` (overall error rate)
- `Latency` (response time)

### 6.2 Alarm Thresholds

| Metric | Warning | Critical |
|--------|---------|----------|
| 4xx Error Rate | >1% | >5% |
| 5xx Error Rate | >0.1% | >1% |
| Latency (p95) | >200ms | >500ms |
| Bandwidth | >100% of baseline | >200% of baseline |

### 6.3 Access Logs

**S3 Bucket**: `portfolio-cloudfront-logs-{account-id}`
**Log Prefix**: `cloudfront/`

---

## 7. Terraform Configuration Summary

### Files Created

1. **cloudfront.tf**: CloudFront distribution configuration
2. **cloudfront-cache-policies.tf**: Custom cache policies
3. **cloudfront-origin-request-policies.tf**: Origin request policies
4. **cloudfront-response-headers-policies.tf**: Security headers
5. **cloudfront-realtime-logs.tf**: Real-time log configuration

### Usage

```bash
# Apply CloudFront configuration
cd .kiro/specs/aws-portfolio-architecture/terraform
terraform apply -var-file=example.tfvars
```

### Outputs

- CloudFront Distribution ID
- CloudFront Domain Name
- WAF Web ACL ID
- Log Bucket Name

---

## 8. Deployment Checklist

- [ ] Review and customize cache behaviors
- [ ] Configure custom error pages
- [ ] Enable WAF integration
- [ ] Set up CloudWatch alarms
- [ ] Configure access logging
- [ ] Test cache invalidation
- [ ] Verify SSL/TLS configuration
- [ ] Test geographic restrictions
- [ ] Validate security headers
- [ ] Monitor real-time logs

---

## 9. Cost Optimization

- Use Lambda@Edge for request manipulation (cost-effective)
- Enable compression to reduce bandwidth costs
- Configure appropriate TTLs to maximize cache hits
- Monitor usage to identify optimization opportunities

---

## 10. Maintenance

- Regular log analysis for performance issues
- Cache invalidation after deployments
- Monitor error rates and adjust configurations
- Update security headers as needed
- Review and update WAF rules quarterly

---

## 11. Quick Reference

### Default Amplify CloudFront Settings

| Setting | Default Value |
|---------|---------------|
| Default TTL | 0 seconds |
| Max TTL | 1 year |
| Min TTL | 0 seconds |
| Compression | Enabled |
| HTTP Version | HTTP/2, HTTP/3 |
| SSL Protocol | TLS 1.2+ |
| Cache Methods | GET, HEAD |
| Forward Headers | Cache-Control, Expires |

### Recommended Custom Settings for Portfolio

| Setting | Recommended Value |
|---------|-------------------|
| Static Assets TTL | 1 year |
| CSS/JS TTL | 24 hours |
| HTML TTL | 0 seconds (no cache) |
| Compression | Enabled |
| Security Headers | Enable all recommended headers |
| WAF Integration | Enable with basic rules |

### Common Cache Invalidation Paths

```bash
# Invalidate entire distribution
aws cloudfront create-invalidation --distribution-id <ID> --paths "/*"

# Invalidate specific paths
aws cloudfront create-invalidation --distribution-id <ID> --paths "/index.html" "/static/*"
```

---

## 12. Best Practices

1. **Use Amplify's automatic CloudFront for simple portfolios**
2. **Customize only when specific requirements exist**
3. **Start with Amplify defaults and add customizations as needed**
4. **Monitor performance metrics and adjust TTLs accordingly**
5. **Regularly update WAF rules and security headers**
6. **Enable access logs for debugging and analysis**
7. **Use CloudWatch alarms for proactive monitoring**
