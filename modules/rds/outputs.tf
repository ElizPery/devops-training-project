output "db_endpoint" {
  description = "Database connection host (endpoint)"
  value       = var.use_aurora ? aws_rds_cluster.aurora[0].endpoint : aws_db_instance.standard[0].endpoint
}

output "aurora_reader_endpoint" {
  description = "Aurora Cluster Reader Endpoint"
  value       = var.use_aurora ? aws_rds_cluster.aurora[0].reader_endpoint : null
}

output "db_security_group_id" {
  description = "ID of the created Security Group"
  value       = aws_security_group.rds.id
}