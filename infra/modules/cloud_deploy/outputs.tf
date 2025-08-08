output "pipeline_name" {
  description = "Name of the delivery pipeline"
  value       = google_clouddeploy_delivery_pipeline.backend.name
}

output "pipeline_id" {
  description = "ID of the delivery pipeline"
  value       = google_clouddeploy_delivery_pipeline.backend.id
}

output "dev_target_name" {
  description = "Name of the dev target"
  value       = google_clouddeploy_target.dev.name
}

output "staging_target_name" {
  description = "Name of the staging target"
  value       = var.create_staging ? google_clouddeploy_target.staging[0].name : ""
}

output "prod_target_name" {
  description = "Name of the production target"
  value       = var.create_production ? google_clouddeploy_target.prod[0].name : ""
}

output "artifact_bucket_name" {
  description = "Name of the artifact storage bucket"
  value       = var.create_artifact_bucket ? google_storage_bucket.artifacts[0].name : var.artifact_storage_bucket
}
