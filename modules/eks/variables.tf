variable "cluster_name" {
  description = "Name of the ShopSphere EKS cluster."
  type        = string
}

variable "cluster_role_arn" {
  description = "IAM role ARN for the EKS control plane."
  type        = string
}

variable "node_role_arn" {
  description = "IAM role ARN for EKS worker nodes."
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version for EKS."
  type        = string
  default     = "1.37"
}

variable "subnet_ids" {
  description = "Subnet IDs used by the EKS cluster and worker nodes."
  type        = list(string)
}

variable "instance_types" {
  description = "EC2 instance types for worker nodes."
  type        = list(string)
  default     = ["t3.small"]
}

variable "min_size" {
  description = "Minimum number of worker nodes."
  type        = number
  default     = 1
}

variable "desired_size" {
  description = "Desired number of worker nodes."
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of worker nodes."
  type        = number
  default     = 2
}
