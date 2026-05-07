terraform {
  required_version = "1.15.1"

  cloud {

    organization = ""

    workspaces {
      name = ""
    }
  }

  required_providers {
    google = {
      source = "hashicorp/google"
    }
  }
}

provider "google" {
  project = ""
  region  = ""
}