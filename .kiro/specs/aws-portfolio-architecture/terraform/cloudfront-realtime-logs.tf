# Real-time logs configuration
resource "aws_cloudfront_realtime_log_config" "portfolio" {
  name        = "portfolio-realtime-logs"
  sampling_rate = 100  # 100% sampling

  delivery_stream_arn = aws_kinesis_stream.cloudfront_logs.arn

  fields = [
    "timestamp",
    "country",
    "uri",
    "bytes",
    "client_ip",
    "user_agent",
    "referer",
    "cookie",
    "host",
    "status",
    "cache_hit_status",
    "protocol",
    "method",
    "query_string"
  ]

  log_name = "portfolio-cloudfront-logs"
}

# Kinesis stream for real-time logs
resource "aws_kinesis_stream" "cloudfront_logs" {
  name             = "${var.project_name}-cloudfront-logs"
  shard_count      = 1
  retention_period = 24

  shard_level_metrics = [
    "IncomingBytes",
    "OutgoingBytes",
    "IteratorAge",
    "WriteProvisionedThroughputExceeded",
    "ReadProvisionedThroughputExceeded"
  ]

  tags = var.tags
}

# CloudWatch log group for logs
resource "aws_cloudwatch_log_group" "cloudfront_logs" {
  name              = "/aws/cloudfront/portfolio/logs"
  retention_in_days = 30

  tags = var.tags
}