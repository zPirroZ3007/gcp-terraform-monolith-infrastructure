resource "google_secret_manager_secret" "redis_auth" {
  secret_id = "redis-auth-string"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "redis_auth" {
  secret      = google_secret_manager_secret.redis_auth.id
  secret_data = google_redis_instance.default.auth_string
}

resource "google_secret_manager_secret_iam_member" "redis_auth_accessor" {
  secret_id = google_secret_manager_secret.redis_auth.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.app_sa.email}"
}

resource "google_redis_instance" "default" {
  name           = "app-redis-cache"
  region         = "<YOUR_REGION>"
  tier           = "STANDARD_HA"
  redis_version  = "REDIS_7_0"
  memory_size_gb = 5
  deletion_protection = true

  authorized_network = google_compute_network.default.id
  connect_mode       = "PRIVATE_SERVICE_ACCESS"

  auth_enabled            = true
  transit_encryption_mode = "SERVER_AUTHENTICATION"

  redis_configs = {
    "maxmemory-policy" = "allkeys-lru"
  }

  depends_on = [google_service_networking_connection.private_vpc_connection]
}