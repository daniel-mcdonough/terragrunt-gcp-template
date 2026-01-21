output "name" {
  description = "Name of the bucket"
  value       = google_storage_bucket.main.name
}

output "url" {
  description = "GCS URL of the bucket"
  value       = google_storage_bucket.main.url
}

output "self_link" {
  description = "Self-link of the bucket"
  value       = google_storage_bucket.main.self_link
}
