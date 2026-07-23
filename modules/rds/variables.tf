variable "name" {
  description = "Name identifier for the database instance or cluster"
  type        = string
}

variable "engine" {
  description = "Database engine type for standalone RDS (e.g., postgres, mysql)"
  type        = string
  default     = "postgres"
}

variable "engine_cluster" {
  description = "Database engine type for Aurora cluster (e.g., aurora-postgresql, aurora-mysql)"
  type        = string
  default     = "aurora-postgresql"
}

variable "aurora_replica_count" {
  description = "Number of reader replica instances to deploy in the Aurora cluster"
  type        = number
  default     = 1
}

variable "aurora_instance_count" {
  description = "Total number of instances for Aurora cluster (1 primary writer + N read replicas)"
  type        = number
  default     = 2
}

variable "engine_version" {
  description = "Database engine version for standalone RDS"
  type        = string
  default     = "14.7"
}

variable "instance_class" {
  description = "Compute instance class for the DB nodes (e.g., db.t3.small)"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Storage capacity allocated in gigabytes (GB) for standalone RDS instance"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Name of the initial database created upon instance creation"
  type        = string
}

variable "username" {
  description = "Master database administrator username"
  type        = string
}

variable "password" {
  description = "Master database administrator password"
  type        = string
  sensitive   = true
}

variable "vpc_id" {
  description = "VPC ID where the database Security Group will be deployed"
  type        = string
}

variable "subnet_private_ids" {
  description = "List of private subnet IDs where the DB Subnet Group will be attached"
  type        = list(string)
}

variable "subnet_public_ids" {
  description = "List of public subnet IDs used when public accessibility is enabled"
  type        = list(string)
}

variable "publicly_accessible" {
  description = "Controls whether the database endpoint is publicly accessible outside the VPC"
  type        = bool
  default     = false
}

variable "multi_az" {
  description = "Enables Multi-AZ deployment for standalone RDS instance high availability"
  type        = bool
  default     = false
}

variable "use_aurora" {
  description = "Set to true to provision an Aurora Cluster, or false to provision standalone RDS"
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Number of days for which automated database backups are retained"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Key-value map of resource tags to assign to all database resources"
  type        = map(string)
  default     = {}
}

variable "parameter_group_family_aurora" {
  description = "DB cluster parameter group family name for Aurora"
  type        = string
  default     = "aurora-postgresql15"
}

variable "engine_version_cluster" {
  description = "Engine version specifically for the Aurora database cluster"
  type        = string
  default     = "15.3"
}

variable "parameter_group_family_rds" {
  description = "DB parameter group family name for standalone RDS"
  type        = string
  default     = "postgres15"
}

variable "parameters" {
  description = "Key-value map of database parameter group configuration parameters"
  type        = map(string)
  default     = {
    max_connections = "200"
    log_statement   = "all"
    work_mem        = "4096"
  }
}