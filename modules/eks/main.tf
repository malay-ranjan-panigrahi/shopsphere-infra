# Create the managed Kubernetes control plane.
resource "aws_eks_cluster" "main" {
  name     = var.cluster_name
  role_arn = var.cluster_role_arn
  version  = var.kubernetes_version

  # Disable automatic self-managed add-on installation.
  bootstrap_self_managed_addons = false

  vpc_config {
    subnet_ids              = var.subnet_ids
    endpoint_private_access = true
    endpoint_public_access  = true

    # Allow Kubernetes API access only from your current public IP.
    public_access_cidrs = ["49.42.130.68/32"]
  }

  access_config {
    # Enable both EKS access entries and legacy aws-auth compatibility.
    authentication_mode = "API_AND_CONFIG_MAP"

    # Grant initial administrator access to the IAM identity creating the cluster.
    bootstrap_cluster_creator_admin_permissions = true
  }

  tags = {
    Name        = var.cluster_name
    Environment = "dev"
    Project     = "ShopSphere"
  }
}

# Create worker capacity through an EKS-managed Auto Scaling Group.
resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${var.cluster_name}-workers"
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.subnet_ids

  instance_types = var.instance_types
  capacity_type  = "ON_DEMAND"
  disk_size      = 20

  scaling_config {
    min_size     = var.min_size
    desired_size = var.desired_size
    max_size     = var.max_size
  }

  update_config {
    max_unavailable = 1
  }

  tags = {
    Name        = "${var.cluster_name}-workers"
    Environment = "dev"
    Project     = "ShopSphere"
  }

  depends_on = [
    aws_eks_cluster.main
  ]
}
