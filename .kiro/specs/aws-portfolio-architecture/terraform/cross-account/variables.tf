# Terraform variables for cross-account access configuration

variable "enable_cross_account" {
  description = "Enable cross-account access configuration"
  type        = bool
  default     = false
}

variable "enable_organizations" {
  description = "Enable AWS Organizations configuration"
  type        = bool
  default     = false
}

variable "source_account_id" {
  description = "Source AWS account ID (for trust relationships)"
  type        = string
  default     = ""
}

variable "target_account_id" {
  description = "Target AWS account ID (where resources are deployed)"
  type        = string
  default     = ""
}

variable "audit_account_id" {
  description = "Audit AWS account ID (for monitoring access)"
  type        = string
  default     = ""
}

variable "external_id" {
  description = "External ID for cross-account trust"
  type        = string
  default     = ""
}

variable "environment" {
  description = "Environment name (e.g., production, staging, development)"
  type        = string
  default     = "production"
}

variable "allowed_regions" {
  description = "List of allowed AWS regions"
  type        = list(string)
  default     = ["us-east-1", "us-west-2", "eu-west-1"]
}

variable "parent_ou_id" {
  description = "Parent OU ID for organizational unit"
  type        = string
  default     = ""
}

variable "session_duration" {
  description = "Session duration for assumed role (in seconds)"
  type        = number
  default     = 3600
}