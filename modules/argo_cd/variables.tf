variable "name" {
  description = "Name of the Helm release"
  type        = string
  default     = "argo-cd"
}

variable "namespace" {
  description = "K8s namespace for Argo CD"
  type        = string
  default     = "argocd"
}

variable "chart_version" {
  description = "Argo CD version of the chart"
  type        = string
  default     = "5.46.4"
}

variable "github_pat" {
  description = "GitHub Personal Access Token for Argo CD repositories"
  type        = string
  sensitive   = true
}