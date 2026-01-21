output "name" {
  description = "Name of the Cloud Run service"
  value       = google_cloud_run_v2_service.main.name
}

output "uri" {
  description = "URI of the Cloud Run service"
  value       = google_cloud_run_v2_service.main.uri
}

output "location" {
  description = "Location of the Cloud Run service"
  value       = google_cloud_run_v2_service.main.location
}

output "latest_ready_revision" {
  description = "Latest ready revision"
  value       = google_cloud_run_v2_service.main.latest_ready_revision
}
