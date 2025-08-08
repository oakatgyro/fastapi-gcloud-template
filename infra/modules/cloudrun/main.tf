resource "google_cloud_run_service" "this" {
  name     = var.service_name
  location = var.region

  metadata {
    annotations = {
      "run.googleapis.com/vpc-access-connector" = var.vpc_connector
      "run.googleapis.com/vpc-access-egress"    = "all"
      "autoscaling.knative.dev/minScale"        = tostring(var.min_instances)
    }
  }

  template {
    spec {
      service_account_name = var.sa_name
      containers {
        image = var.image

        resources {
          limits = {
            memory = var.memory
            cpu    = var.cpu
          }
        }

        dynamic "env" {
          for_each = var.env_secrets
          content {
            name = env.key
            value_from {
              secret_key_ref {
                name = env.value
                key  = "latest"
              }
            }
          }
        }
      }
    }
  }

  traffic {
    percent         = 100
    latest_revision = true
  }
}
