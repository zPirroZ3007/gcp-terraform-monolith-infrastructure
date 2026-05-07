resource "google_sql_user" "app_sa_user" {
  name     = trimsuffix(google_service_account.app_sa.email, ".gserviceaccount.com")
  instance = google_sql_database_instance.instance.name
  type     = "CLOUD_IAM_SERVICE_ACCOUNT"
}

resource "google_sql_database" "database" {
  name     = "database"
  instance = google_sql_database_instance.instance.name
}

resource "google_sql_database_instance" "instance" {
  name             = "app-database-instance"
  region           = "<YOUR_REGION>"
  database_version = "POSTGRES_18"
  settings {
    tier    = "db-f1-micro"
    edition = "ENTERPRISE"

    backup_configuration {
      enabled = true
    }

    ip_configuration {
      ipv4_enabled                                  = false
      private_network                               = google_compute_network.default.self_link
      enable_private_path_for_google_cloud_services = false
    }

    database_flags {
      name  = "cloudsql.iam_authentication"
      value = "on"
    }
  }

  deletion_protection = true
}

output "database_host" {
  value = google_sql_database_instance.instance.private_ip_address
}