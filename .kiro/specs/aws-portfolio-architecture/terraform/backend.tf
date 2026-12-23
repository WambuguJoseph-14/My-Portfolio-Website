# Terraform Backend Configuration
# Joseph Wambugu Portfolio - AWS Deployment Architecture

# S3 backend for remote state storage
terraform {
  backend "s3" {
    # These values should be configured in a local.tf or terraform.tfvars
    bucket         = "amplify-deployment-state-joseph-wambugu"
    key            = "aws-portfolio-architecture/amplify-integration/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "amplify-deployment-locks-joseph-wambugu"
    kms_key_id     = "alias/amplify-deployment-state"
  }

  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Provider configuration
provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = "Joseph Wambugu Portfolio"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}

# Additional provider configurations for multi-region support
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

provider "aws" {
  alias  = "us_west_2"
  region = "us-west-2"
}