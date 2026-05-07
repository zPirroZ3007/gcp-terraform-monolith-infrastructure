resource "google_artifact_registry_repository" "app-repo" {
  location      = "<YOUR_REGION>"
  repository_id = "app"
  format        = "DOCKER"
}