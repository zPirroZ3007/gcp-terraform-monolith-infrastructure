# GCP Infrastructure — Terraform

Production-ready infrastructure on Google Cloud Platform, managed with Terraform and HCP Terraform.

## Architecture

```
Internet
   │
   ▼
Global Load Balancer (EXTERNAL_MANAGED)
   ├── HTTP :80  → 301 redirect to HTTPS
   └── HTTPS :443 (custom domain, managed SSL cert)
           │
           ▼
    Cloud Run
    ingress: internal load balancer only
           │
           ├── Cloud SQL (PostgreSQL) — private IP via VPC peering
           └── Memorystore Redis (STANDARD_HA) — private service access
```

All services run in a custom VPC with private networking. Cloud Run uses VPC egress restricted to private ranges, so Cloud SQL and Redis are never exposed to the internet.

## Stack

- **Compute** — Cloud Run (serverless, auto-scaling)
- **Database** — Cloud SQL for PostgreSQL with IAM authentication
- **Cache** — Memorystore Redis with auth and TLS
- **Networking** — Custom VPC, private service access, no public IPs on data services
- **TLS** — Google-managed SSL certificate
- **Registry** — Artifact Registry (Docker)
- **Secrets** — Secret Manager
- **IaC** — Terraform + Terraform Cloud

## Files

| File | Description |
|---|---|
| `main.tf` | Provider and remote backend configuration |
| `apis.tf` | GCP APIs enabled on the project |
| `network.tf` | VPC, subnet, private service access peering |
| `cloud_run.tf` | Cloud Run service and service account |
| `cloud_sql.tf` | Cloud SQL instance, database, IAM user |
| `memorystore.tf` | Redis instance and auth secret |
| `artifact_registry.tf` | Docker repository |
| `lb.tf` | Global load balancer, SSL cert, URL maps, forwarding rules |
