variable "repository_id" {
  description = "Repository ID for Artifact Registry"
  type        = string
}

variable "location" {
  description = "Location for Artifact Registry"
  type        = string
}

variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "labels" {
  description = "Labels to apply to the repository"
  type        = map(string)
  default     = {}
}

variable "immutable_tags" {
  description = "Whether tags are immutable"
  type        = bool
  default     = false
}

variable "keep_versions_count" {
  description = "Number of versions to keep"
  type        = number
  default     = 10
}

variable "cleanup_older_than" {
  description = "Delete images older than this duration (e.g., '30d')"
  type        = string
  default     = "30d"
}

variable "keep_tagged_versions" {
  description = "Whether to keep tagged versions"
  type        = bool
  default     = true
}

variable "keep_tag_prefixes" {
  description = "Tag prefixes to keep"
  type        = list(string)
  default     = ["v", "release"]
}

variable "cloud_run_service_account" {
  description = "Cloud Run service account email"
  type        = string
}

variable "cloud_build_service_account" {
  description = "Cloud Build service account email"
  type        = string
  default     = ""
}

variable "cloud_deploy_service_account" {
  description = "Cloud Deploy service account email"
  type        = string
  default     = ""
}
