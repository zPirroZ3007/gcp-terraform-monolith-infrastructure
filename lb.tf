resource "google_compute_region_network_endpoint_group" "neg" {
  name                  = "app-neg"
  project               = "<YOUR_PROJECT_ID>"
  network_endpoint_type = "SERVERLESS"
  region                = "<YOUR_REGION>"

  cloud_run {
    service = google_cloud_run_v2_service.default.name
  }
}

resource "google_compute_backend_service" "app" {
  name                  = "app-backend"
  project               = "<YOUR_PROJECT_ID>"
  protocol              = "HTTP"
  load_balancing_scheme = "EXTERNAL_MANAGED"

  backend {
    group = google_compute_region_network_endpoint_group.neg.id
  }

  log_config {
    enable      = false
    sample_rate = 1.0
  }
}

resource "google_compute_backend_service" "default_404" {
  name                  = "default-404"
  project               = "<YOUR_PROJECT_ID>"
  protocol              = "HTTP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
}

resource "google_compute_url_map" "default" {
  name            = "app-url-map"
  project         = "<YOUR_PROJECT_ID>"
  default_service = google_compute_backend_service.default_404.id

  host_rule {
    hosts        = ["<YOUR_DOMAIN>"]
    path_matcher = "app"
  }

  path_matcher {
    name            = "app"
    default_service = google_compute_backend_service.app.id
  }
}

resource "google_compute_managed_ssl_certificate" "default" {
  name    = "app-ssl-cert"
  project = "<YOUR_PROJECT_ID>"

  managed {
    domains = [
      "<YOUR_DOMAIN>"
    ]
  }
}

resource "google_compute_url_map" "http_redirect" {
  name    = "app-http-redirect"
  project = "<YOUR_PROJECT_ID>"

  default_url_redirect {
    https_redirect         = true
    redirect_response_code = "MOVED_PERMANENTLY_DEFAULT"
    strip_query            = false
  }
}

resource "google_compute_target_http_proxy" "default" {
  name    = "app-http-proxy"
  project = "<YOUR_PROJECT_ID>"
  url_map = google_compute_url_map.http_redirect.id
}

resource "google_compute_target_https_proxy" "default" {
  name             = "app-https-proxy"
  project          = "<YOUR_PROJECT_ID>"
  url_map          = google_compute_url_map.default.id
  ssl_certificates = [google_compute_managed_ssl_certificate.default.id]
}

resource "google_compute_global_forwarding_rule" "https" {
  name                  = "app-forwarding-rule-https"
  project               = "<YOUR_PROJECT_ID>"
  target                = google_compute_target_https_proxy.default.id
  port_range            = "443"
  ip_address            = google_compute_global_address.lb_ip.id
  load_balancing_scheme = "EXTERNAL_MANAGED"
}

resource "google_compute_global_forwarding_rule" "http" {
  name                  = "app-forwarding-rule-http"
  project               = "<YOUR_PROJECT_ID>"
  target                = google_compute_target_http_proxy.default.id
  port_range            = "80"
  ip_address            = google_compute_global_address.lb_ip.id
  load_balancing_scheme = "EXTERNAL_MANAGED"
}

resource "google_compute_global_address" "lb_ip" {
  name = "app-lb-ip"
}

output "load_balancer_ip" {
  value = google_compute_global_address.lb_ip.address
}