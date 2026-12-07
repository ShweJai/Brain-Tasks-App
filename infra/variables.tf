variable "region" {
  type    = string
  default = "us-east-1"
}

variable "name" {
  type    = string
  default = "brain-tasks-app"
}

variable "cluster_name" {
  description = "Existing EKS cluster to deploy to"
  type        = string
  default     = "devops-eks"
}

variable "github_repo" {
  description = "owner/repo of the source repository"
  type        = string
  default     = "ShweJai/Brain-Tasks-App"
}

variable "branch" {
  type    = string
  default = "main"
}
