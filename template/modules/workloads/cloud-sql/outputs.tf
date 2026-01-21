output "instance_name" {
  description = "Name of the Cloud SQL instance"
  value       = google_sql_database_instance.main.name
}

output "instance_connection_name" {
  description = "Connection name for Cloud SQL Proxy"
  value       = google_sql_database_instance.main.connection_name
}

output "private_ip_address" {
  description = "Private IP address of the instance"
  value       = google_sql_database_instance.main.private_ip_address
}

output "public_ip_address" {
  description = "Public IP address (if enabled)"
  value       = google_sql_database_instance.main.public_ip_address
}

output "database_name" {
  description = "Name of the default database"
  value       = google_sql_database.main.name
}

output "database_user" {
  description = "Name of the database user"
  value       = google_sql_user.main.name
}

output "database_password" {
  description = "Password for the database user"
  value       = random_password.db_password.result
  sensitive   = true
}

output "connection_string" {
  description = "Connection string for the database"
  value       = "postgresql://${google_sql_user.main.name}@${google_sql_database_instance.main.private_ip_address}:5432/${google_sql_database.main.name}"
  sensitive   = true
}

output "iam_users" {
  description = "List of IAM users with database access"
  value       = var.iam_users
}

output "iam_admins" {
  description = "List of IAM admins with database access"
  value       = var.iam_admins
}

output "iam_database_users" {
  description = "IAM database users created (PostgreSQL only)"
  value       = [for user in google_sql_user.iam_users : user.name]
}
