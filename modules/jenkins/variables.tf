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

variable "github_pat" {
  type        = string
  description = "GitHub Personal Access Token for Jenkins"
  sensitive   = true
}

variable "jenkins_admin_password" {
  type        = string
  description = "Jenkins Admin Password"
  sensitive   = true
}

variable "ecr_repository_arn" {
  type        = string
  description = "ARN of the ECR repository for Jenkins IAM policy"
}

variable "git_repository_url" {
  description = "URL of the Git repository for CI/CD"
  type        = string
  default     = "https://github.com/ElizPery/devops-training-project.git" # Ваш URL за замовчуванням
}