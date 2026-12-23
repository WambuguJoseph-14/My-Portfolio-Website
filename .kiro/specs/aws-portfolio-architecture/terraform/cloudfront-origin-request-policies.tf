# Origin request policy for static assets
resource "aws_cloudfront_origin_request_policy" "static_assets" {
  name        = "portfolio-static-assets-origin-request-policy"
  comment     = "Origin request policy for static assets"

  cookies_config {
    cookie_behavior = "none"
  }

  headers_config {
    header_behavior = "none"
  }

  query_strings_config {
    query_string_behavior = "all"
  }

  tags = var.tags
}

# Origin request policy for dynamic content
resource "aws_cloudfront_origin_request_policy" "dynamic_content" {
  name        = "portfolio-dynamic-content-origin-request-policy"
  comment     = "Origin request policy for dynamic content"

  cookies_config {
    cookie_behavior = "none"
  }

  headers_config {
    header_behavior = "whitelist"
    headers {
      items = ["Cache-Control", "Authorization"]
    }
  }

  query_strings_config {
    query_string_behavior = "whitelist"
    query_strings {
      items = ["utm_source", "utm_medium", "utm_campaign"]
    }
  }

  tags = var.tags
}