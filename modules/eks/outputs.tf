output "cluster_name" {
  description = "ShopSphere EKS cluster name."
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "EKS Kubernetes API endpoint."
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_security_group_id" {
  description = "EKS cluster security group ID."
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "node_group_arn" {
  description = "EKS managed node group ARN."
  value       = aws_eks_node_group.main.arn
}

# Expose the IAM role ARN for the Kubernetes service account annotation.
output "load_balancer_controller_role_arn" {
  value = aws_iam_role.load_balancer_controller.arn
}
