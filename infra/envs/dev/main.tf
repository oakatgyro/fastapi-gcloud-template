locals {
  project_id = var.project_id
  region     = var.region
  env        = "dev"

  labels = {
    environment = local.env
    managed_by  = "terraform"
    project     = var.project_name
  }
}

# Artifact Registry for Docker images
module "artifact_registry" {
  source = "../../modules/artifact_registry"

  repository_id               = "${var.project_name}-${local.env}"
  location                    = local.region
  project_id                  = local.project_id
  labels                      = local.labels
  cloud_run_service_account   = google_service_account.cloud_run.email
  cloud_build_service_account = "${local.project_id}@cloudbuild.gserviceaccount.com"
}

# Secret Manager
module "secret_manager" {
  source = "../../modules/secret_manager"

  secrets = [
    "postgres-password-${local.env}",
    "api-key-${local.env}",
  ]
}

# Cloud Run Service
module "cloud_run" {
  source = "../../modules/cloudrun"

  service_name = "${var.project_name}-${local.env}"
  region       = local.region
  image        = "${module.artifact_registry.repository_url}/${var.project_name}:latest"
  sa_name      = google_service_account.cloud_run.email

  env_secrets = {
    POSTGRES_PASSWORD = "postgres-password-${local.env}"
    API_KEY           = "api-key-${local.env}"
  }

  depends_on = [
    module.secret_manager
  ]
}

# Cloud Deploy Pipeline
module "cloud_deploy" {
  source = "../../modules/cloud_deploy"

  location                = local.region
  pipeline_name           = "${var.project_name}-pipeline"
  cloud_run_location      = local.region
  artifact_storage_bucket = "${local.project_id}-deploy-artifacts"
  dev_service_account     = google_service_account.cloud_deploy.email
  labels                  = local.labels

  create_staging    = true
  create_production = true
}
