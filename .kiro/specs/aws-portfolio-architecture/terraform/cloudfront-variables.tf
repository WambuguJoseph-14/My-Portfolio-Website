variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "portfolio"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "prod"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default = {
    Project     = "portfolio"
    Environment = "prod"
    ManagedBy   = "terraform"
  }
}

variable "amplify_app_url" {
  description = "URL of the Amplify app"
  type        = string
}

variable "enable_field_level_encryption" {
  description = "Enable field-level encryption"
  type        = bool
  default     = false
}

variable "geo_restriction_type" {
  description = "Geo restriction type (none, whitelist, blacklist)"
  type        = string
  default     = "none"
}

variable "geo_allowed_locations" {
  description = "List of allowed locations for geo restriction"
  type        = list(string)
  default     = []
}