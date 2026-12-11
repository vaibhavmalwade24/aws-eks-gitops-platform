variable "cluster_role_name" {
  description = "IAM role name for the EKS control plane"
  type        = string
}

variable "node_role_name" {
  description = "IAM role name for EKS worker nodes"
  type        = string
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}