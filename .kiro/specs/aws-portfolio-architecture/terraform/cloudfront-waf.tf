# WAF Web ACL for CloudFront
resource "aws_wafv2_web_acl" "portfolio" {
  name        = "portfolio-web-acl"
  description = "WAF Web ACL for portfolio website"
  scope       = "CLOUDFRONT"

  # Default action
  default_action {
    allow {}
  }

  # Rules
  rule {
    name     = "rate-based-rule"
    priority = 1

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = 1000
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "RateBasedRule"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "sql-injection-rule"
    priority = 2

    action {
      block {}
    }

    statement {
      sql_injection_match_statement {
        text_transformation {
          priority = 1
          type     = "COMPRESS_WHITE_SPACE"
        }

        text_transformation {
          priority = 2
          type     = "LOWERCASE"
        }

        query_string {
          match_variable {
            text_transformation {
              priority = 1
              type     = "COMPRESS_WHITE_SPACE"
            }

            text_transformation {
              priority = 2
              type     = "LOWERCASE"
            }

            type = "QUERY_STRING"
          }
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "SQLInjectionRule"
      sampled_requests_enabled   = true
    }
  }

  rule {
    name     = "xss-rule"
    priority = 3

    action {
      block {}
    }

    statement {
      xss_match_statement {
        text_transformation {
          priority = 1
          type     = "COMPRESS_WHITE_SPACE"
        }

        text_transformation {
          priority = 2
          type     = "LOWERCASE"
        }

        query_string {
          match_variable {
            text_transformation {
              priority = 1
              type     = "COMPRESS_WHITE_SPACE"
            }

            text_transformation {
              priority = 2
              type     = "LOWERCASE"
            }

            type = "QUERY_STRING"
          }
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "XSSRule"
      sampled_requests_enabled   = true
    }
  }

  # Bot control rule
  rule {
    name     = "bot-control-rule"
    priority = 4

    action {
      count {}
    }

    statement {
      bot_control_statement {
        inspection_mode = "COUNT"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "BotControlRule"
      sampled_requests_enabled   = true
    }
  }

  # Visibility configuration
  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "PortfolioWebACL"
    sampled_requests_enabled   = true
  }

  tags = var.tags
}