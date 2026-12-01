output "service_uris" {
  description = "URIs for the individual services"
  value = {
    app = module.app.uri
  }
}

output "secret_configuration" {
  description = "Google Cloud Console URL to configure secret values"
  value       = "https://console.cloud.google.com/security/secret-manager/secrets?project=${module.project.project_id}"
}

output "oauth_redirect_uri" {
  description = "OAuth 2.0 redirect_uri value to register with Veracross"
  value = "${module.app.uri}/oauth2/veracross/redirect"
}

output "authorize_url" {
  description = "URL to authorize delegated service account Data API access"
  value       = "${module.app.uri}/oauth2/veracross/authorize"
}
