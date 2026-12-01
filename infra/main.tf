terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "8.12"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

locals {
  services = {
    app = "."
  }
  source_path = "${path.root}/.."
}


module "project" {
  source = "git::ssh://git@github.com/groton-school/terraform.git//modules/project?ref=v1.1.0"

  project_id = var.project_id
}

module "artifacts" {
  source = "git::ssh://git@github.com/groton-school/terraform.git//modules/artifacts?ref=v1.1.0"

  project_id  = module.project.project_id
  region      = var.region
  source_path = local.source_path
  services    = local.services
}

module "runners" {
  source = "git::ssh://git@github.com/groton-school/terraform.git//modules/runners?ref=v1.1.0"

  project_id = module.project.project_id
  services   = keys(local.services)
}

locals {
  service_uris = {
    app = coalesce(
      var.app_url,
      "https://${local.services.app}-${module.project.number}.${var.region}.run.app"
    )
  }
}

module "app" {
  source = "git::ssh://git@github.com/groton-school/terraform.git//modules/service?ref=v1.1.0"

  project_id      = module.project.project_id
  region          = var.region
  name            = "major-commitments"
  image           = module.artifacts.uris.app
  service_account = module.runners.emails.app
  secrets_read_only = {
    "VERACROSS_CREDENTIALS" = <<-EOT
      {
        "school_route": "groton",
        "client_id": ""
        "client_secret": ""
        "redirect_uri": "${local.service_uris.app}/oauth2/veracross/redirect"
      }
    EOT
  }
  secrets_read_write = {
    "VERACROSS_REFRESH_TOKEN" = "Will be replaced when app is authorized"
  }
  env_vars = {
    "GOOGLE_CLOUD_PROJECT" = module.project.project_id
    "PUBLIC_URL"           = local.service_uris.app
    "DEBUG"                = var.debug
  }
  min_instance_count = 1
  max_instance_count = 1
  public = true
}
