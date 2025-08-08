output "service_url" {
  description = "URL of the Cloud Run service"
  value       = google_cloud_run_service.this.status[0].url
}

output "service_name" {
  description = "Name of the Cloud Run service"
  value       = google_cloud_run_service.this.name
}

output "service_id" {
  description = "ID of the Cloud Run service"
  value       = google_cloud_run_service.this.id
}
