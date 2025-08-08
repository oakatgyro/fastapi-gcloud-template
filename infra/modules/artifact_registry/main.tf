resource "google_artifact_registry_repository" "docker" {
  repository_id = var.repository_id
  format        = "DOCKER"
  description   = "Docker repository for ${var.repository_id}"

  labels = var.labels

  docker_config {
    immutable_tags = var.immutable_tags
  }

  cleanup_policies {
    id     = "keep-minimum-versions"
    action = "KEEP"

    most_recent_versions {
      keep_count = var.keep_versions_count
    }
  }

  cleanup_policies {
    id     = "delete-old-images"
    action = "DELETE"

    condition {
      tag_state  = "ANY"
      older_than = var.cleanup_older_than
    }
  }

  dynamic "cleanup_policies" {
    for_each = var.keep_tagged_versions ? [1] : []
    content {
      id     = "keep-tagged"
      action = "KEEP"

      condition {
        tag_state    = "TAGGED"
        tag_prefixes = var.keep_tag_prefixes
      }
    }
  }
}

resource "google_artifact_registry_repository_iam_member" "cloud_run_reader" {
  repository = google_artifact_registry_repository.docker.name
  role       = "roles/artifactregistry.reader"
  member     = "serviceAccount:${var.cloud_run_service_account}"
}

resource "google_artifact_registry_repository_iam_member" "cloud_build_writer" {
  count      = var.cloud_build_service_account != "" ? 1 : 0
  repository = google_artifact_registry_repository.docker.name
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${var.cloud_build_service_account}"
}

resource "google_artifact_registry_repository_iam_member" "cloud_deploy_reader" {
  count      = var.cloud_deploy_service_account != "" ? 1 : 0
  repository = google_artifact_registry_repository.docker.name
  role       = "roles/artifactregistry.reader"
  member     = "serviceAccount:${var.cloud_deploy_service_account}"
}
