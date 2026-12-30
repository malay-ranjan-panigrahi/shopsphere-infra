variable "project_name" {
  description = "Name used for ShopSphere infrastructure resources."
  type        = string
  default     = "shopsphere-dev"
}

variable "vpc_cidr" {
  description = "CIDR range for the ShopSphere VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Availability Zones used by the public subnets."
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "CIDR ranges assigned to public subnets."
  type        = list(string)
}
