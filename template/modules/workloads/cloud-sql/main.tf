# Cloud SQL Module
# Creates a Cloud SQL instance with private IP, backups, and HA options

locals {
  labels = merge(
    var.default_labels,
    {
      workload = "cloud-sql"
      instance = var.name
    },
    var.extra_labels
  )

  is_postgres = length(regexall("^POSTGRES", var.database_version)) > 0
  is_mysql    = length(regexall("^MYSQL", var.database_version)) > 0

  # Merge IAM auth flag with user-provided flags
  iam_auth_flag = var.enable_iam_authentication ? [
    {
      name  = "cloudsql.iam_authentication"
      value = "on"
    }
  ] : []
  all_database_flags = concat(local.iam_auth_flag, var.database_flags)

  # Extract email from principal for IAM database users (user:email -> email, serviceAccount:sa@proj.iam... -> sa@proj.iam...)
  iam_user_emails = [
    for principal in var.iam_users :
    length(regexall("^(user|serviceAccount):", principal)) > 0 ? split(":", principal)[1] : principal
  ]
}

# Random suffix for instance name (Cloud SQL names must be unique and can't be reused for a week)
resource "random_id" "instance_suffix" {
  byte_length = 2
}

# Cloud SQL Instance
resource "google_sql_database_instance" "main" {
  name                = "${var.name}-${random_id.instance_suffix.hex}"
  project             = var.project_id
  region              = var.region
  database_version    = var.database_version
  deletion_protection = var.deletion_protection

  settings {
    tier                  = var.tier
    availability_type     = var.availability_type
    disk_size             = var.disk_size
    disk_type             = var.disk_type
    disk_autoresize       = var.disk_autoresize
    disk_autoresize_limit = var.disk_autoresize_limit

    user_labels = local.labels

    ip_configuration {
      ipv4_enabled    = var.ipv4_enabled
      private_network = var.network_self_link
      ssl_mode        = var.ssl_mode

      dynamic "authorized_networks" {
        for_each = var.authorized_networks
        content {
          name  = authorized_networks.value.name
          value = authorized_networks.value.value
        }
      }
    }

    backup_configuration {
      enabled                        = var.backup_enabled
      start_time                     = var.backup_start_time
      location                       = var.backup_location
      point_in_time_recovery_enabled = local.is_postgres ? var.point_in_time_recovery_enabled : false
      transaction_log_retention_days = var.transaction_log_retention_days

      backup_retention_settings {
        retained_backups = var.retained_backups
        retention_unit   = "COUNT"
      }
    }

    maintenance_window {
      day          = var.maintenance_window_day
      hour         = var.maintenance_window_hour
      update_track = var.maintenance_window_update_track
    }

    dynamic "database_flags" {
      for_each = local.all_database_flags
      content {
        name  = database_flags.value.name
        value = database_flags.value.value
      }
    }

    insights_config {
      query_insights_enabled  = true
      query_plans_per_minute  = 5
      query_string_length     = 1024
      record_application_tags = true
      record_client_address   = true
    }
  }

  # Ensure private service connection is ready before creating instance
  depends_on = [var.private_service_connection_id]

  lifecycle {
    prevent_destroy = false # Set via deletion_protection instead
  }
}

# Default Database
resource "google_sql_database" "main" {
  name     = var.database_name
  project  = var.project_id
  instance = google_sql_database_instance.main.name
  charset  = local.is_postgres ? "UTF8" : "utf8mb4"
}

# Random password for database user
resource "random_password" "db_password" {
  length  = 32
  special = true
}

# Database User
resource "google_sql_user" "main" {
  name     = var.database_user
  project  = var.project_id
  instance = google_sql_database_instance.main.name
  password = random_password.db_password.result

  # For PostgreSQL, don't delete user if it owns objects
  deletion_policy = local.is_postgres ? "ABANDON" : null
}

# =============================================================================
# IAM Access Control
# =============================================================================

# Grant Cloud SQL Client role to users (allows connection)
resource "google_project_iam_member" "sql_client_users" {
  for_each = toset(var.iam_users)

  project = var.project_id
  role    = "roles/cloudsql.client"
  member  = each.value
}

# Grant Cloud SQL Instance User role to users (allows IAM authentication)
resource "google_project_iam_member" "sql_instance_users" {
  for_each = toset(var.iam_users)

  project = var.project_id
  role    = "roles/cloudsql.instanceUser"
  member  = each.value
}

# Grant Cloud SQL Admin role to admins
resource "google_project_iam_member" "sql_admins" {
  for_each = toset(var.iam_admins)

  project = var.project_id
  role    = "roles/cloudsql.admin"
  member  = each.value
}

# Create IAM database users (PostgreSQL only - for IAM authentication)
resource "google_sql_user" "iam_users" {
  for_each = var.enable_iam_authentication && local.is_postgres ? toset(local.iam_user_emails) : toset([])

  name     = each.value
  project  = var.project_id
  instance = google_sql_database_instance.main.name
  type     = length(regexall("gserviceaccount.com$", each.value)) > 0 ? "CLOUD_IAM_SERVICE_ACCOUNT" : "CLOUD_IAM_USER"

  deletion_policy = "ABANDON"
}
