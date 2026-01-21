# Service Account Module
# Creates a service account with optional IAM bindings

resource "google_service_account" "main" {
  account_id   = var.account_id
  display_name = var.display_name != "" ? var.display_name : var.account_id
  description  = var.description
  project      = var.project_id
}

# Grant roles to the service account at project level
resource "google_project_iam_member" "roles" {
  for_each = toset(var.project_roles)

  project = var.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.main.email}"
}
