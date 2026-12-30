terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region  = "eu-north-1"
  profile = "shopsphere-terraform"
}

# Create a dedicated bucket for Terraform remote state.
resource "aws_s3_bucket" "terraform_state" {
  bucket = "shopsphere-terraform-state-612601323333"

  # Prevent accidental deletion of the Terraform state bucket.
  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name        = "ShopSphere Terraform State"
    Environment = "dev"
    Project     = "ShopSphere"
  }
}

# Enforce bucket-owner ownership and disable ACL-based access.
resource "aws_s3_bucket_ownership_controls" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# Enable versioning to recover previous Terraform state versions.
resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Encrypt Terraform state at rest using S3-managed encryption.
resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Prevent public access to Terraform state.
resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
