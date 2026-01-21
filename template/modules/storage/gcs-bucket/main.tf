# GCS Bucket Module
# Creates a GCS bucket with standard security settings

locals {
  labels = merge(
    var.default_labels,
    {
      workload = "storage"
      bucket   = var.name
    },
    var.extra_labels
  )
}

resource "google_storage_bucket" "main" {
  name                        = var.name
  project                     = var.project_id
  location                    = var.location
  storage_class               = var.storage_class
  force_destroy               = var.force_destroy
  uniform_bucket_level_access = true

  labels = local.labels

  dynamic "versioning" {
    for_each = var.versioning_enabled ? [1] : []
    content {
      enabled = true
    }
  }

  dynamic "lifecycle_rule" {
    for_each = var.lifecycle_rules
    content {
      action {
        type          = lifecycle_rule.value.action_type
        storage_class = lookup(lifecycle_rule.value, "storage_class", null)
      }
      condition {
        age                   = lookup(lifecycle_rule.value, "age", null)
        num_newer_versions    = lookup(lifecycle_rule.value, "num_newer_versions", null)
        matches_storage_class = lookup(lifecycle_rule.value, "matches_storage_class", null)
      }
    }
  }

  dynamic "cors" {
    for_each = var.cors_origins != null ? [1] : []
    content {
      origin          = var.cors_origins
      method          = var.cors_methods
      response_header = var.cors_response_headers
      max_age_seconds = var.cors_max_age_seconds
    }
  }
}

# Grant access to service accounts
resource "google_storage_bucket_iam_member" "readers" {
  for_each = toset(var.readers)

  bucket = google_storage_bucket.main.name
  role   = "roles/storage.objectViewer"
  member = each.value
}

resource "google_storage_bucket_iam_member" "writers" {
  for_each = toset(var.writers)

  bucket = google_storage_bucket.main.name
  role   = "roles/storage.objectUser"
  member = each.value
}

resource "google_storage_bucket_iam_member" "admins" {
  for_each = toset(var.admins)

  bucket = google_storage_bucket.main.name
  role   = "roles/storage.admin"
  member = each.value
}
