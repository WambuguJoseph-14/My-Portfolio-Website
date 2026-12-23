# Custom cache policy for static assets
resource "aws_cloudfront_cache_policy" "static_assets" {
  name        = "portfolio-static-assets-cache-policy"
  comment     = "Cache policy for static assets with 1-year TTL"
  min_ttl     = 0
  default_ttl = 31536000
  max_ttl     = 31536000

  parameters_in_cache_key {
    include_cookies = false
    include_headers = []
    include_query_strings = false
  }

  tags = var.tags
}

# Custom cache policy for static files
resource "aws_cloudfront_cache_policy" "static_files" {
  name        = "portfolio-static-files-cache-policy"
  comment     = "Cache policy for static files with 24-hour TTL"
  min_ttl     = 0
  default_ttl = 86400
  max_ttl     = 86400

  parameters_in_cache_key {
    include_cookies = false
    include_headers = []
    include_query_strings = false
  }

  tags = var.tags
}

# Custom cache policy for HTML
resource "aws_cloudfront_cache_policy" "html" {
  name        = "portfolio-html-cache-policy"
  comment     = "Cache policy for HTML files with no caching"
  min_ttl     = 0
  default_ttl = 0
  max_ttl     = 0

  parameters_in_cache_key {
    include_cookies = false
    include_headers = ["Cache-Control"]
    include_query_strings = true
  }

  tags = var.tags
}

# Custom cache policy for API responses
resource "aws_cloudfront_cache_policy" "api_responses" {
  name        = "portfolio-api-responses-cache-policy"
  comment     = "Cache policy for API responses with 5-minute TTL"
  min_ttl     = 0
  default_ttl = 300
  max_ttl     = 300

  parameters_in_cache_key {
    include_cookies = false
    include_headers = []
    include_query_strings = true
  }

  tags = var.tags
}