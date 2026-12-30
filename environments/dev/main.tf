terraform {
  required_version = ">= 1.5.0"

  backend "s3" {
    bucket       = "shopsphere-terraform-state-612601323333"
    key          = "shopsphere/dev/terraform.tfstate"
    region       = "eu-north-1"
    profile      = "shopsphere-terraform"
    encrypt      = true
    use_lockfile = true
  }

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

# ECR Public management API is available through us-east-1.
provider "aws" {
  alias   = "us_east_1"
  region  = "us-east-1"
  profile = "shopsphere-terraform"
}

# Create the ShopSphere Dev VPC and its public subnets.
module "vpc" {
  source = "../../modules/vpc"

  project_name = "shopsphere-dev"
  vpc_cidr     = "10.0.0.0/16"

  availability_zones = [
    "eu-north-1a",
    "eu-north-1b"
  ]

  public_subnet_cidrs = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]
}

module "ecr" {
  source = "../../modules/ecr"

  providers = {
    aws.us_east_1 = aws.us_east_1
  }
}

# Create IAM roles required by the EKS cluster and worker nodes.
module "iam" {
  source = "../../modules/iam"

  project_name = "shopsphere-dev"
}

# Create the EKS cluster and its managed worker node group.
module "eks" {
  source = "../../modules/eks"

  cluster_name       = "shopsphere-dev-cluster"
  cluster_role_arn   = module.iam.eks_cluster_role_arn
  node_role_arn      = module.iam.eks_node_role_arn
  kubernetes_version = "1.36"

  subnet_ids = module.vpc.public_subnet_ids

  # Keep the initial demo worker capacity minimal.
  instance_types = ["t3.small"]
  desired_size   = 2
  min_size       = 2
  max_size       = 2

  # Ensure IAM policies are attached before EKS resources are created.
  depends_on = [module.iam]
}
