output "cloud_run_url" {
  description = "URL of the Cloud Run service"
  value       = module.cloud_run.service_url
}

output "artifact_registry_url" {
  description = "URL of the Artifact Registry repository"
  value       = module.artifact_registry.repository_url
}

output "cloud_deploy_pipeline" {
  description = "Name of the Cloud Deploy pipeline"
  value       = module.cloud_deploy.pipeline_name
}

output "service_accounts" {
  description = "Service account emails"
  value = {
    cloud_run    = google_service_account.cloud_run.email
    cloud_deploy = google_service_account.cloud_deploy.email
  }
}
