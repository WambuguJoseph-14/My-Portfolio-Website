# CloudFront Performance Optimization Guide

## 1. Overview

This guide provides comprehensive recommendations for optimizing CloudFront performance for Joseph Wambugu's portfolio website.

## 2. Caching Optimization

### 2.1 TTL Recommendations

| File Type | Default TTL | Max TTL | Cache-Control Header |
|-----------|-------------|---------|---------------------|
| Static Assets (images, fonts) | 1 year (31536000s) | 1 year | `public, max-age=31536000, immutable` |
| CSS/JS Files | 24 hours (86400s) | 24 hours | `public, max-age=86400` |
| HTML Files | 0 seconds | 0 seconds | `no-cache, no-store, must-revalidate` |
| API Responses | 5 minutes (300s) | 5 minutes | `public, max-age=300` |

### 2.2 Cache Invalidation Strategy

**When to Invalidate**:
- After deployment updates
- After critical bug fixes
- After security updates
- After content changes

**Invalidation Commands**:
```bash
# Invalidate entire distribution
aws cloudfront create-invalidation --distribution-id <ID> --paths "/*"

# Invalidate specific paths
aws cloudfront create-invalidation --distribution-id <ID> --paths "/index.html" "/static/*"

# Invalidate by file type
aws cloudfront create-invalidation --distribution-id <ID> --paths "/images/*" "/assets/*"
```

### 2.3 Cache Hit Optimization

**Strategies**:
- Use consistent URLs (no unnecessary query parameters)
- Normalize query string parameters
- Implement proper cache headers in origin
- Use cache-friendly file naming (include content hash)

**Cache Hit Targets**:
- Static Assets: >95% cache hit rate
- CSS/JS: >90% cache hit rate
- HTML: ~0% cache hit rate (by design)

## 3. Compression Settings

### 3.1 Content Types to Compress

| Content Type | Compression Level | notes |
|--------------|-------------------|-------|
| text/html | High | HTML pages |
| text/css | High | Stylesheets |
| text/javascript | High | JavaScript files |
| application/javascript | High | ES modules |
| application/json | Medium | API responses |
| text/plain | High | Plain text |
| text/xml | High | XML feeds |
| application/xml | High | XML feeds |

### 3.2 Compression Levels

**Gzip**: Default (optimal for most cases)
**Brotli**: Enable for modern browsers (better compression, higher CPU)

**Recommendation**: Enable both Gzip and Brotli, with Brotli as priority for supported browsers.

### 3.3 Compression Configuration

```hcl
# In CloudFront distribution configuration
compress = true  # Enable compression

# Content types to compress
# (handled automatically by CloudFront)
```

## 4. Performance Monitoring

### 4.1 Key Metrics

| Metric | Warning | Critical | Description |
|--------|---------|----------|-------------|
| Requests | - | - | Total requests |
| 4xxErrorRate | >1% | >5% | Client errors |
| 5xxErrorRate | >0.1% | >1% | Server errors |
| Latency (p95) | >200ms | >500ms | Response time |
| CacheHitRatio | <80% | <60% | Cache effectiveness |
| BytesDownloaded | >100% baseline | >200% baseline | Bandwidth usage |

### 4.2 CloudWatch Dashboards

Create CloudWatch dashboards with widgets for:
- Request count over time
- Error rate trends
- Cache hit ratio
- Latency percentiles
- Bandwidth usage

### 4.3 Log Analysis

**Key Log Fields to Monitor**:
- `cache-hit-status`: HIT/MISS
- `status`: HTTP status codes
- `bytes`: Response size
- `client-ip`: geographic distribution
- `user-agent`: browser/device analysis

## 5. Origin Optimization

### 5.1 Origin Configuration

**Settings**:
- Origin Protocol Policy: HTTPS only
- Origin Read Timeout: 30 seconds
- Origin Keep-Alive: 10 seconds
- Origin Path: Empty (or specify if needed)

### 5.2 Connection Pooling

**Recommendations**:
- Enable HTTP/2 for origin connections
- Use connection keep-alive
- Configure appropriate connection limits

## 6. Edge Location Optimization

### 6.1 Geographic Optimization

**Strategies**:
- Use geo-restriction to focus on key markets
- Monitor edge location performance
- Consider Lambda@Edge for location-based optimizations

### 6.2 Edge Location Monitoring

**Monitor**:
- Regional latency metrics
- Edge location error rates
- Geographic distribution of traffic

## 7. Cost Optimization

### 7.1 Bandwidth Optimization

**Strategies**:
- Enable compression to reduce bandwidth
- Optimize image sizes and formats
- Use appropriate TTLs to maximize cache hits

### 7.2 Request Optimization

**Strategies**:
- Minimize redirects
- Reduce number of requests through bundling
- Use sprite sheets for multiple images

### 7.3 Cost Monitoring

**Set up alerts**:
- Monthly cost alerts
- Usage spike alerts
- Anomaly detection

## 8. Security Optimization

### 8.1 Security Headers

**Recommended Headers**:
- Strict-Transport-Security
- X-Content-Type-Options
- X-Frame-Options
- X-XSS-Protection
- Content-Security-Policy
- Referrer-Policy

### 8.2 WAF Integration

**Rules**:
- SQL injection protection
- XSS protection
- Rate-based rules
- Geographic restrictions
- Bot control

## 9. Best Practices

### 9.1 General Best Practices

1. Use Amplify's automatic CloudFront for simple portfolios
2. Customize only when specific requirements exist
3. Start with Amplify defaults and add customizations as needed
4. Monitor performance metrics and adjust TTLs accordingly
5. Regularly update WAF rules and security headers
6. Enable access logs for debugging and analysis
7. Use CloudWatch alarms for proactive monitoring

### 9.2 Cache Best Practices

1. Set long TTLs for static assets with content hashes
2. Use short or no TTL for HTML files
3. Implement cache invalidation after deployments
4. Normalize query string parameters
5. Use cache-friendly URL structures

### 9.3 Performance Best Practices

1. Enable compression for all text-based assets
2. Use HTTP/2 or HTTP/3 when possible
3. Configure appropriate cache headers
4. Monitor and optimize cache hit ratios
5. Use CDN for all static assets

## 10. Troubleshooting

### 10.1 Common Issues

**Low Cache Hit Rate**:
- Check TTL settings
- Verify cache headers in origin
- Review query string handling

**High Latency**:
- Check edge location configuration
- Verify origin response times
- Review compression settings

**Bandwidth Costs High**:
- Enable compression
- Optimize image sizes
- Review cache invalidation frequency

### 10.2 Debugging Commands

```bash
# Check cache hit status
aws cloudfront get-invalidation --distribution-id <ID> --id <INVALIDATION-ID>

# View CloudFront logs
aws s3 ls s3://<bucket-name>/cloudfront/

# Test endpoint performance
curl -I https://<cloudfront-domain>.cloudfront.net
```

## 11. Quick Reference

### Recommended Cache Headers

```nginx
# Static assets (images, fonts)
Cache-Control: public, max-age=31536000, immutable

# CSS/JS files
Cache-Control: public, max-age=86400

# HTML files
Cache-Control: no-cache, no-store, must-revalidate
```

### Default CloudFront Settings

| Setting | Default Value |
|---------|---------------|
| Default TTL | 0 seconds |
| Max TTL | 1 year |
| Min TTL | 0 seconds |
| Compression | Enabled |
| HTTP Version | HTTP/2, HTTP/3 |

### Performance Targets

| Metric | Target |
|--------|--------|
| Cache Hit Ratio | >80% |
| Global Latency | <100ms |
| Error Rate | <1% |
| Bandwidth Efficiency | >50% reduction via compression |
