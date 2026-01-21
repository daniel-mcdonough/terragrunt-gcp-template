# Cloud Run Module
# Deploys a Cloud Run service with VPC connector and optional Cloud SQL connection

locals {
  labels = merge(
    var.default_labels,
    {
      workload = "cloud-run"
      service  = var.name
    },
    var.extra_labels
  )

  # Build environment variables map
  env_vars = merge(var.environment_variables, var.secrets)
}

# Cloud Run Service
resource "google_cloud_run_v2_service" "main" {
  name     = var.name
  location = var.region
  project  = var.project_id

  template {
    service_account = var.service_account_email

    scaling {
      min_instance_count = var.min_instances
      max_instance_count = var.max_instances
    }

    dynamic "vpc_access" {
      for_each = var.vpc_connector_id != null ? [1] : []
      content {
        connector = var.vpc_connector_id
        egress    = var.vpc_egress
      }
    }

    containers {
      image = var.image

      resources {
        limits = {
          cpu    = var.cpu
          memory = var.memory
        }
        cpu_idle          = var.cpu_idle
        startup_cpu_boost = var.startup_cpu_boost
      }

      dynamic "env" {
        for_each = local.env_vars
        content {
          name  = env.key
          value = env.value
        }
      }

      # Cloud SQL connections
      dynamic "volume_mounts" {
        for_each = length(var.cloudsql_connections) > 0 ? [1] : []
        content {
          name       = "cloudsql"
          mount_path = "/cloudsql"
        }
      }

      ports {
        container_port = var.container_port
      }

      dynamic "startup_probe" {
        for_each = var.startup_probe_path != null ? [1] : []
        content {
          http_get {
            path = var.startup_probe_path
            port = var.container_port
          }
          initial_delay_seconds = var.startup_probe_initial_delay
          period_seconds        = var.startup_probe_period
          failure_threshold     = var.startup_probe_failure_threshold
        }
      }

      dynamic "liveness_probe" {
        for_each = var.liveness_probe_path != null ? [1] : []
        content {
          http_get {
            path = var.liveness_probe_path
            port = var.container_port
          }
          period_seconds    = var.liveness_probe_period
          failure_threshold = var.liveness_probe_failure_threshold
        }
      }
    }

    # Cloud SQL volume
    dynamic "volumes" {
      for_each = length(var.cloudsql_connections) > 0 ? [1] : []
      content {
        name = "cloudsql"
        cloud_sql_instance {
          instances = var.cloudsql_connections
        }
      }
    }

    labels = local.labels
  }

  labels = local.labels

  lifecycle {
    ignore_changes = [
      client,
      client_version,
    ]
  }
}

# Allow unauthenticated access if specified
resource "google_cloud_run_v2_service_iam_member" "public" {
  count = var.allow_unauthenticated ? 1 : 0

  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.main.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

# Grant invoker access to specific members
resource "google_cloud_run_v2_service_iam_member" "invokers" {
  for_each = toset(var.invokers)

  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.main.name
  role     = "roles/run.invoker"
  member   = each.value
}
