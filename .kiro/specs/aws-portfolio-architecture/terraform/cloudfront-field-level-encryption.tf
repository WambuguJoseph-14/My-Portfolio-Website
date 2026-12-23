# Field-level encryption configuration (optional - for form submissions)
resource "aws_cloudfront_field_level_encryption_profile" "portfolio" {
  comment          = "Field-level encryption profile for portfolio"
  name             = "portfolio-fle-profile"
  public_key_ids   = [aws_cloudfront_public_key.portfolio.id]
  content_type     = "application/x-www-form-urlencoded"

  encryption_entities {
    items {
      pattern = "email|phone|message"
      public_key_id = aws_cloudfront_public_key.portfolio.id
    }
  }
}

# Public key for field-level encryption
resource "aws_cloudfront_public_key" "portfolio" {
  comment      = "Public key for portfolio field-level encryption"
  encoded_key  = file("certs/fle-public-key.pem")
  name         = "portfolio-fle-public-key"
}

# Field-level encryption configuration
resource "aws_cloudfront_field_level_encryption_config" "portfolio" {
  comment              = "Field-level encryption config for portfolio"
  content_type_profile = aws_cloudfront_field_level_encryption_profile.portfolio.content_type_profile
  public_key_ids       = [aws_cloudfront_public_key.portfolio.id]
  query_string_deep_link = false
  software_ssl_method  = "sni-only"
}