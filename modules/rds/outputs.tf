output "db_name" {
  description = "The name of the database"
  value       = var.db_name
}

output "db_port" {
  description = "The database connection port"
  value       = var.db_port
}

output "db_username" {
  description = "The master username for the database"
  value       = var.username
  sensitive   = true
}

output "db_subnet_group_name" {
  description = "The name of the DB subnet group"
  value       = aws_db_subnet_group.default.name
}

output "db_instance_id" {
  description = "The RDS instance ID / Aurora Cluster ID"
  value       = var.use_aurora ? try(aws_rds_cluster.aurora[0].id, "") : try(aws_db_instance.standard[0].id, "")
}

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