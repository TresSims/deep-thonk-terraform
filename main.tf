module "vault" {
  source = "./vault"

  initial_password           = var.initial_password
  human_user_emails          = var.human_user_emails
  oidc_redirect_uris         = var.oidc_redirect_uris
  oidc_private_redirect_uris = var.oidc_private_redirect_uris
}

module "technitium" {
  source = "./technitium"
}

module "tailscale" {
  source = "./tailscale"
}
