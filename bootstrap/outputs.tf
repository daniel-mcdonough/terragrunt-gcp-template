output "project_id" {
  description = "Project ID for terraform state"
  value       = google_project.terraform_state.project_id
}

output "project_number" {
  description = "Project number"
  value       = google_project.terraform_state.number
}

output "bucket_name" {
  description = "Name of the terraform state bucket"
  value       = google_storage_bucket.terraform_state.name
}

output "bucket_url" {
  description = "URL of the terraform state bucket"
  value       = google_storage_bucket.terraform_state.url
}
