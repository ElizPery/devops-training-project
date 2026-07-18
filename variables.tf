variable "jenkins_admin_password" {
  type        = string
  description = "Jenkins Admin Password"
  sensitive   = true 
}

variable "github_pat" {
  type      = string
  sensitive = true
}