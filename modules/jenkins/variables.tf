variable "kubeconfig" {
  description = "Path to the kubeconfig file"
  type        = string
  default     = null
}

variable "cluster_name" {
  description = "Kubernetes Cluster Name"
  type        = string
}

variable "oidc_provider_arn" {
  description = "The ARN of the OIDC Provider for EKS IRSA"
  type        = string
}

variable "oidc_provider_url" {
  description = "The URL of the OIDC Provider for EKS IRSA"
  type        = string
}