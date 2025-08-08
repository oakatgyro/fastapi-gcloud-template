resource "google_clouddeploy_delivery_pipeline" "backend" {
  location    = var.location
  name        = var.pipeline_name
  description = "Delivery pipeline for ${var.pipeline_name}"

  labels = var.labels

  serial_pipeline {
    stages {
      target_id = google_clouddeploy_target.dev.name
      profiles  = ["dev"]

      strategy {
        standard {
          verify = var.enable_verification
        }
      }
    }

    dynamic "stages" {
      for_each = var.create_staging ? [1] : []
      content {
        target_id = google_clouddeploy_target.staging[0].name
        profiles  = ["staging"]

        strategy {
          standard {
            verify = var.enable_verification
          }
        }
      }
    }

    dynamic "stages" {
      for_each = var.create_production ? [1] : []
      content {
        target_id = google_clouddeploy_target.prod[0].name
        profiles  = ["prod"]

        strategy {
          canary {
            runtime_config {
              cloud_run {
                automatic_traffic_control = true
              }
            }

            canary_deployment {
              percentages = var.canary_percentages
              verify      = var.enable_verification
            }
          }
        }
      }
    }
  }
}

resource "google_clouddeploy_target" "dev" {
  location    = var.location
  name        = "${var.pipeline_name}-dev"
  description = "Development environment target"

  labels = merge(var.labels, {
    environment = "dev"
  })

  require_approval = false

  run {
    location = var.cloud_run_location
  }

  execution_configs {
    usages           = ["RENDER", "DEPLOY", "VERIFY"]
    service_account  = var.dev_service_account
    artifact_storage = var.artifact_storage_bucket
  }
}

resource "google_clouddeploy_target" "staging" {
  count       = var.create_staging ? 1 : 0
  location    = var.location
  name        = "${var.pipeline_name}-staging"
  description = "Staging environment target"

  labels = merge(var.labels, {
    environment = "staging"
  })

  require_approval = var.staging_require_approval

  run {
    location = var.cloud_run_location
  }

  execution_configs {
    usages           = ["RENDER", "DEPLOY", "VERIFY"]
    service_account  = var.staging_service_account
    artifact_storage = var.artifact_storage_bucket
  }
}

resource "google_clouddeploy_target" "prod" {
  count       = var.create_production ? 1 : 0
  location    = var.location
  name        = "${var.pipeline_name}-prod"
  description = "Production environment target"

  labels = merge(var.labels, {
    environment = "prod"
  })

  require_approval = var.prod_require_approval

  run {
    location = var.cloud_run_location
  }

  execution_configs {
    usages           = ["RENDER", "DEPLOY", "VERIFY"]
    service_account  = var.prod_service_account
    artifact_storage = var.artifact_storage_bucket
  }
}

resource "google_clouddeploy_automation" "promote" {
  count             = var.enable_auto_promote ? 1 : 0
  location          = var.location
  name              = "${var.pipeline_name}-auto-promote"
  description       = "Auto-promotion for ${var.pipeline_name}"
  delivery_pipeline = google_clouddeploy_delivery_pipeline.backend.name
  service_account   = var.automation_service_account

  labels = var.labels

  selector {
    targets {
      id = google_clouddeploy_target.dev.name
    }
  }

  rules {
    promote_release_rule {
      id                    = "promote-to-staging"
      wait                  = var.auto_promote_wait
      destination_target_id = var.create_staging ? google_clouddeploy_target.staging[0].name : ""
    }
  }
}

resource "google_storage_bucket" "artifacts" {
  count = var.create_artifact_bucket ? 1 : 0

  name     = var.artifact_storage_bucket
  location = var.location

  uniform_bucket_level_access = true

  lifecycle_rule {
    condition {
      age = 30
    }
    action {
      type = "Delete"
    }
  }
}
