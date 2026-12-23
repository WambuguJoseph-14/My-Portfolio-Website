# Security headers policy
resource "aws_cloudfront_response_headers_policy" "security" {
  name        = "portfolio-security-headers"
  comment     = "Security headers for portfolio website"

  security_headers_config {
    frame_options {
      frame_option = "DENY"
      override     = true
    }

    xss_protection {
      mode         = "block"
      override     = true
      protection   = true
    }

    content_type_options {
      override = true
    }

    strict_transport_security {
      access_control_max_age_sec = 31536000
      include_subdomains       = true
      override                 = true
      preload                  = true
    }

    referrer_policy {
      referrer_policy = "strict-origin-when-cross-origin"
    }

    content_security_policy {
      content_security_policy = "default-src 'self'; img-src 'self' data:; font-src 'self'; script-src 'self' 'unsafe-inline' 'unsafe-eval'; style-src 'self' 'unsafe-inline'"
      override                = true
    }

    permissions_policy {
      permissions {
        feature_type = "geolocation"
        value        = "'none'"
      }

        feature_type = "midi"
        value        = "'none'"
      }

        feature_type = "camera"
        value        = "'none'"
      }
    }
  }

  remove_headers_config {
    headers {
      header = "Server"
    }
    headers {
      header = "X-Powered-By"
    }
  }

  tags = var.tags
}

# Static assets headers policy
resource "aws_cloudfront_response_headers_policy" "static_assets" {
  name        = "portfolio-static-assets-headers"
  comment     = "Headers for static assets"

  security_headers_config {
    frame_options {
      frame_option = "DENY"
      override     = true
    }

    xss_protection {
      mode         = "block"
      override     = true
      protection   = true
    }

    content_type_options {
      override = true
    }

    strict_transport_security {
      access_control_max_age_sec = 31536000
      include_subdomains       = true
      override                 = true
      preload                  = true
    }
  }

  custom_headers_config {
    items {
      header   = "Cache-Control"
      value    = "public, max-age=31536000, immutable"
      override = true
    }
  }

  tags = var.tags
}

# Static files headers policy
resource "aws_cloudfront_response_headers_policy" "static_files" {
  name        = "portfolio-static-files-headers"
  comment     = "Headers for static files"

  security_headers_config {
    frame_options {
      frame_option = "DENY"
      override     = true
    }

    xss_protection {
      mode         = "block"
      override     = true
      protection   = true
    }

    content_type_options {
      override = true
    }

    strict_transport_security {
      access_control_max_age_sec = 31536000
      include_subdomains       = true
      override                 = true
      preload                  = true
    }
  }

  custom_headers_config {
    items {
      header   = "Cache-Control"
      value    = "public, max-age=86400"
      override = true
    }
  }

  tags = var.tags
}

# HTML headers policy
resource "aws_cloudfront_response_headers_policy" "html" {
  name        = "portfolio-html-headers"
  comment     = "Headers for HTML files"

  security_headers_config {
    frame_options {
      frame_option = "DENY"
      override     = true
    }

    xss_protection {
      mode         = "block"
      override     = true
      protection   = true
    }

    content_type_options {
      override = true
    }

    strict_transport_security {
      access_control_max_age_sec = 31536000
      include_subdomains       = true
      override                 = true
      preload                  = true
    }
  }

  custom_headers_config {
    items {
      header   = "Cache-Control"
      value    = "no-cache, no-store, must-revalidate"
      override = true
    }
  }

  tags = var.tags
}