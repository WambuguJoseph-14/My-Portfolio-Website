# Route 53 Resolver Configuration for Joseph Wambugu Portfolio
# This module implements Route 53 Resolver for hybrid DNS scenarios

variable "vpc_id" {
  description = "VPC ID for resolver configuration"
  type        = string
  default     = ""
}

variable "resolver_endpoint_ip_count" {
  description = "Number of IPs for resolver endpoint"
  type        = number
  default     = 2
}

variable "resolver_cidr_block" {
  description = "CIDR block for resolver endpoints"
  type        = string
  default     = "10.0.0.0/28"
}

variable "resolver_security_group_name" {
  description = "Name for resolver security group"
  type        = string
  default     = "route53-resolver-sg"
}

variable "vpc_cidr_block" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for inbound resolver endpoint"
  type        = list(string)
  default     = []
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for outbound resolver endpoint"
  type        = list(string)
  default     = []
}

# Route 53 Resolver Endpoint (Inbound)
resource "aws_route53_resolver_endpoint" "inbound" {
  count = var.vpc_id != "" && length(var.private_subnet_ids) > 0 ? 1 : 0

  name          = "inbound-resolver-endpoint"
  direction     = "INBOUND"
  security_group_ids = [aws_security_group.resolver.id]
  subnet_ids    = var.private_subnet_ids

  tags = {
    Name        = "inbound-resolver-${var.vpc_id}"
    Environment = "production"
  }
}

# Route 53 Resolver Endpoint (Outbound)
resource "aws_route53_resolver_endpoint" "outbound" {
  count = var.vpc_id != "" && length(var.public_subnet_ids) > 0 ? 1 : 0

  name          = "outbound-resolver-endpoint"
  direction     = "OUTBOUND"
  security_group_ids = [aws_security_group.resolver.id]
  subnet_ids    = var.public_subnet_ids

  tags = {
    Name        = "outbound-resolver-${var.vpc_id}"
    Environment = "production"
  }
}

# Route 53 Resolver Rule
resource "aws_route53_resolver_rule" "forward_to_onprem" {
  count = var.vpc_id != "" ? 1 : 0

  name            = "forward-to-onprem"
  domain_name     = "local.internal"
  resolver_endpoint_id = aws_route53_resolver_endpoint.inbound[0].id
  target_ip       = ["10.0.0.10", "10.0.0.11"]
  protocol        = "DNS"

  tags = {
    Name        = "forward-to-onprem"
    Environment = "production"
  }
}

# Security Group for Resolver
resource "aws_security_group" "resolver" {
  count = var.vpc_id != "" ? 1 : 0

  name        = var.resolver_security_group_name
  description = "Security group for Route 53 Resolver"
  vpc_id      = var.vpc_id

  ingress {
    description = "DNS traffic from VPC (UDP)"
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    cidr_blocks = [var.vpc_cidr_block]
  }

  ingress {
    description = "DNS traffic from VPC (TCP)"
    from_port   = 53
    to_port     = 53
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.resolver_security_group_name}-${var.vpc_id}"
    Environment = "production"
  }
}

# Output Resolver IDs
output "inbound_resolver_endpoint_id" {
  description = "Inbound resolver endpoint ID"
  value       = var.vpc_id != "" && length(var.private_subnet_ids) > 0 ? aws_route53_resolver_endpoint.inbound[0].id : null
}

output "outbound_resolver_endpoint_id" {
  description = "Outbound resolver endpoint ID"
  value       = var.vpc_id != "" && length(var.public_subnet_ids) > 0 ? aws_route53_resolver_endpoint.outbound[0].id : null
}

output "resolver_security_group_id" {
  description = "Resolver security group ID"
  value       = var.vpc_id != "" ? aws_security_group.resolver[0].id : null
}

output "resolver_rule_id" {
  description = "Resolver rule ID"
  value       = var.vpc_id != "" ? aws_route53_resolver_rule.forward_to_onprem[0].id : null
}