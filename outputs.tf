output "oidc_issuer" {
  description = "Issuer URL to configure on OIDC relying parties"
  value       = module.vault.oidc_issuer
}

output "oidc_client_id" {
  description = "Client ID for the deep-thonk-oidc client"
  value       = module.vault.oidc_client_id
}

output "oidc_client_secret" {
  description = "Client secret for the deep-thonk-oidc client"
  value       = module.vault.oidc_client_secret
  sensitive   = true
}
