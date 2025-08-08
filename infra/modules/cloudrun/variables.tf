variable "service_name" {
  description = "Name of the Cloud Run service"
  type        = string
}

variable "region" {
  description = "GCP region for Cloud Run service"
  type        = string
}

variable "image" {
  description = "Container image to deploy"
  type        = string
}

variable "sa_name" {
  description = "Service account name for Cloud Run"
  type        = string
}

variable "vpc_connector" {
  description = "VPC connector for private networking"
  type        = string
  default     = ""
}

variable "min_instances" {
  description = "Minimum number of instances"
  type        = number
  default     = 0
}

variable "memory" {
  description = "Memory limit for containers"
  type        = string
  default     = "512Mi"
}

variable "cpu" {
  description = "CPU limit for containers"
  type        = string
  default     = "1"
}

variable "env_secrets" {
  description = "Environment variables from Secret Manager"
  type        = map(string)
  default     = {}
}
