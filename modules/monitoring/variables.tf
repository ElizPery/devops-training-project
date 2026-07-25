variable "namespace" {
  description = "Kubernetes namespace where monitoring tools will be deployed"
  type        = string
  default     = "monitoring"
}

variable "grafana_admin_password" {
  description = "Admin password for Grafana web interface"
  type        = string
  default     = "admin123"
  sensitive   = true
}

variable "prometheus_chart_version" {
  description = "Helm chart version for Prometheus"
  type        = string
  default     = "25.27.0"
}

variable "grafana_chart_version" {
  description = "Helm chart version for Grafana"
  type        = string
  default     = "7.3.0"
}