variable "location" {
  description = "Location for Cloud Deploy resources"
  type        = string
}

variable "pipeline_name" {
  description = "Name of the delivery pipeline"
  type        = string
}

variable "labels" {
  description = "Labels to apply to resources"
  type        = map(string)
  default     = {}
}

variable "cloud_run_location" {
  description = "Location for Cloud Run services"
  type        = string
}

variable "artifact_storage_bucket" {
  description = "GCS bucket for artifact storage"
  type        = string
}

variable "create_artifact_bucket" {
  description = "Whether to create the artifact storage bucket"
  type        = bool
  default     = true
}

variable "enable_verification" {
  description = "Enable verification for deployments"
  type        = bool
  default     = false
}

variable "create_staging" {
  description = "Create staging environment"
  type        = bool
  default     = true
}

variable "create_production" {
  description = "Create production environment"
  type        = bool
  default     = true
}

variable "canary_percentages" {
  description = "Canary deployment percentages"
  type        = list(number)
  default     = [25, 50, 75]
}

variable "dev_service_account" {
  description = "Service account for dev deployments"
  type        = string
}

variable "staging_service_account" {
  description = "Service account for staging deployments"
  type        = string
  default     = ""
}

variable "prod_service_account" {
  description = "Service account for production deployments"
  type        = string
  default     = ""
}

variable "staging_require_approval" {
  description = "Require approval for staging deployments"
  type        = bool
  default     = false
}

variable "prod_require_approval" {
  description = "Require approval for production deployments"
  type        = bool
  default     = true
}

variable "enable_auto_promote" {
  description = "Enable automatic promotion"
  type        = bool
  default     = false
}

variable "automation_service_account" {
  description = "Service account for automation"
  type        = string
  default     = ""
}

variable "auto_promote_wait" {
  description = "Wait time before auto-promotion"
  type        = string
  default     = "3600s"
}
