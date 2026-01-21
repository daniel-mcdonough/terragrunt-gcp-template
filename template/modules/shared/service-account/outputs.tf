output "email" {
  description = "Email address of the service account"
  value       = google_service_account.main.email
}

output "id" {
  description = "ID of the service account"
  value       = google_service_account.main.id
}

output "name" {
  description = "Fully-qualified name of the service account"
  value       = google_service_account.main.name
}

output "member" {
  description = "IAM member string for this service account"
  value       = "serviceAccount:${google_service_account.main.email}"
}
