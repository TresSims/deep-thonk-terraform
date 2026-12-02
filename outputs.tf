output "oidc_issuer" {
  description = "Issuer URL to configure on OIDC relying parties"
  value       = module.vault.oidc_issuer
}

output "oidc_client_id" {
  description = "Client ID for the OpenBao public OIDC client"
  value       = module.vault.oidc_client_id
}
