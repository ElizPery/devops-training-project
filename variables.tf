variable "aws_region" {
  type        = string
  default     = "us-west-2"
  description = "AWS Deployment Region"
}

variable "cluster_name" {
  type    = string
  default = "eks-cluster-demo"
}

variable "ecr_name" {
  type    = string
  default = "lesson-5-ecr"
}

variable "vpc_cidr_block" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_subnets" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "private_subnets" {
  type    = list(string)
  default = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
}

variable "availability_zones" {
  type    = list(string)
  default = ["us-west-2a", "us-west-2b", "us-west-2c"]
}

variable "vpc_name" {
  type    = string
  default = "lesson-5-vpc"
}

variable "github_pat" {
  type        = string
  sensitive   = true
  description = "Personal Access Token for GitHub GitOps authentication"
}

variable "jenkins_admin_password" {
  type        = string
  sensitive   = true
  description = "Initial Jenkins Admin Password"
}

variable "db_password" {
  description = "Master password for the database"
  type        = string
  sensitive   = true
}

variable "grafana_admin_password" {
  description = "Admin password for Grafana web interface"
  type        = string
  sensitive   = true
}

variable "eks_public_access_cidrs" {
  description = "Trusted CIDRs for EKS public API"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}