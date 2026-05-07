resource "google_service_account" "app_sa" {
  account_id   = "app-sa"
  display_name = "App Service Account"
  project      = "<YOUR_PROJECT_ID>"
}

resource "google_project_iam_member" "app_sa_sql_client" {
  project = "<YOUR_PROJECT_ID>"
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${google_service_account.app_sa.email}"
}

resource "google_project_iam_member" "app_sa_sql_instance_user" {
  project = "<YOUR_PROJECT_ID>"
  role    = "roles/cloudsql.instanceUser"
  member  = "serviceAccount:${google_service_account.app_sa.email}"
}

resource "google_cloud_run_v2_service" "default" {
  name                 = "app-srv"
  location             = "<YOUR_REGION>"
  deletion_protection  = true
  ingress              = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
  default_uri_disabled = true
  invoker_iam_disabled = true

  scaling {
    min_instance_count = 1
    max_instance_count = 5
  }

  template {
    service_account = google_service_account.app_sa.email

    vpc_access {
      network_interfaces {
        network    = google_compute_network.default.name
        subnetwork = google_compute_subnetwork.default-subnet.name
      }
      egress = "PRIVATE_RANGES_ONLY"
    }

    containers {
      image = "<YOUR_REGION>-docker.pkg.dev/<YOUR_PROJECT_ID>/app/app:latest"
      ports {
        container_port = 8080
      }

      env {
        name  = "REDIS_HOST"
        value = google_redis_instance.default.host
      }

      env {
        name = "REDIS_AUTH"
        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.redis_auth.secret_id
            version = "latest"
          }
        }
      }
    }
  }
}