# Key used to sign ID tokens for the OIDC clients.
resource "vault_identity_oidc_key" "deep_thonk" {
  name             = "deep-thonk-oidc"
  algorithm        = "RS256"
  rotation_period  = 86400
  verification_ttl = 86400
}

# OpenBao requires PKCE for public clients. The name change replaces the
# existing confidential client because OpenBao does not allow in-place type changes.
resource "vault_identity_oidc_client" "deep_thonk" {
  name        = "deep-thonk-oidc-public"
  key         = vault_identity_oidc_key.deep_thonk.name
  client_type = "public"

  redirect_uris = var.oidc_redirect_uris
  assignments   = [vault_identity_oidc_assignment.humans.name]

  id_token_ttl     = 3600
  access_token_ttl = 3600
}

# Wekan does not implement PKCE, so it needs a confidential client. OpenBao
# only requires PKCE for public clients.
resource "vault_identity_oidc_client" "private" {
  name        = "deep-thonk-oidc-private"
  key         = vault_identity_oidc_key.deep_thonk.name
  client_type = "confidential"

  redirect_uris = var.oidc_private_redirect_uris
  assignments   = [vault_identity_oidc_assignment.humans.name]

  id_token_ttl     = 3600
  access_token_ttl = 3600
}

# The key is created before the clients, so the allowed client IDs are added
# separately instead of on the key itself (which would create a cycle).
resource "vault_identity_oidc_key_allowed_client_id" "deep_thonk" {
  key_name          = vault_identity_oidc_key.deep_thonk.name
  allowed_client_id = vault_identity_oidc_client.deep_thonk.client_id
}

resource "vault_identity_oidc_key_allowed_client_id" "private" {
  key_name          = vault_identity_oidc_key.deep_thonk.name
  allowed_client_id = vault_identity_oidc_client.private.client_id
}

# Allow every userpass user managed in users.tf to authenticate through this
# client. Entity IDs are stable because the entities are created in users.tf.
resource "vault_identity_oidc_assignment" "humans" {
  name       = "deep-thonk-users"
  entity_ids = [for entity in vault_identity_entity.humans : entity.id]
}

# Exposes the users' identity group memberships as the standard `groups` claim
# when a relying party requests the `groups` scope.
resource "vault_identity_oidc_scope" "groups" {
  name        = "groups"
  description = "OpenBao identity group memberships"

  template = <<EOT
{
  "groups": {{identity.entity.groups.names}}
}
EOT
}

# Adds a human-readable username for relying parties such as the Kubernetes
# API server, which is more useful than the entity ID in the `sub` claim.
resource "vault_identity_oidc_scope" "profile" {
  name        = "profile"
  description = "Basic user profile claims"

  template = <<EOT
{
  "preferred_username": {{identity.entity.aliases.${vault_auth_backend.userpass.accessor}.name}}
}
EOT
}

resource "vault_identity_oidc_scope" "email" {
  name        = "email"
  description = "Email address from OpenBao identity metadata"

  template = <<EOT
{
  "email": {{identity.entity.metadata.email}}
}
EOT
}

resource "vault_identity_oidc_provider" "deep_thonk" {
  name          = "deep-thonk-oidc"
  issuer_host   = "openbao.k8s.deep-thonk.com"
  https_enabled = true

  allowed_client_ids = [
    vault_identity_oidc_client.deep_thonk.client_id,
    vault_identity_oidc_client.private.client_id,
  ]
  scopes_supported = [
    vault_identity_oidc_scope.email.name,
    vault_identity_oidc_scope.groups.name,
    vault_identity_oidc_scope.profile.name,
  ]
}

output "oidc_issuer" {
  description = "Issuer URL to configure on OIDC relying parties"
  value       = vault_identity_oidc_provider.deep_thonk.issuer
}

output "oidc_client_id" {
  description = "Client ID for the OpenBao public OIDC client"
  value       = vault_identity_oidc_client.deep_thonk.client_id
}

# Shared OIDC credentials for relying parties that cannot use the public PKCE
# client. External Secrets consumers read these from kubernetes/data/shared/oidc.
resource "vault_kv_secret_v2" "shared_oidc" {
  mount = vault_mount.kubernetes.path
  name  = "shared/oidc"

  data_json = jsonencode({
    client_id     = vault_identity_oidc_client.private.client_id
    client_secret = vault_identity_oidc_client.private.client_secret
  })

  depends_on = [vault_kv_secret_backend_v2.kubernetes]
}
