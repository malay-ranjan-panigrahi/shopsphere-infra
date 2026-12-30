terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      configuration_aliases = [aws.us_east_1]
    }
  }
}

# Manage the existing ShopSphere backend public repository.
resource "aws_ecrpublic_repository" "backend" {
  provider        = aws.us_east_1
  repository_name = "shopsphere-backend"
  lifecycle {
    ignore_changes = [catalog_data]
  }
}

# Manage the existing ShopSphere frontend public repository.
resource "aws_ecrpublic_repository" "frontend" {
  provider        = aws.us_east_1
  repository_name = "shopsphere-frontend"
  lifecycle {
    ignore_changes = [catalog_data]
  }
}
