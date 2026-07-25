output "namespace" {
  description = "The namespace where monitoring components are installed"
  value       = kubernetes_namespace.monitoring.metadata[0].name
}

output "grafana_service_name" {
  description = "Name of the Grafana Kubernetes service"
  value       = helm_release.grafana.name
}

output "port_forward_command" {
  description = "Command to access Grafana web UI via port-forwarding"
  value       = "kubectl port-forward -n ${kubernetes_namespace.monitoring.metadata[0].name} svc/grafana 3000:80"
}