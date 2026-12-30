output "vpc_id" {
  description = "ShopSphere Dev VPC ID."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "ShopSphere Dev public subnet IDs."
  value       = module.vpc.public_subnet_ids
}

output "eks_cluster_name" {
  description = "ShopSphere EKS cluster name."
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "ShopSphere EKS API endpoint."
  value       = module.eks.cluster_endpoint
}

output "eks_node_group_arn" {
  description = "ShopSphere EKS managed node group ARN."
  value       = module.eks.node_group_arn
}

output "backend_ecr_uri" {
  description = "Existing ShopSphere backend ECR Public repository."
  value       = module.ecr.backend_repository_uri
}

output "frontend_ecr_uri" {
  description = "Existing ShopSphere frontend ECR Public repository."
  value       = module.ecr.frontend_repository_uri
}
