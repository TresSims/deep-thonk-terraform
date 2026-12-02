module "vault" {
  source = "./vault"

  initial_password   = var.initial_password
  oidc_redirect_uris = var.oidc_redirect_uris
}

module "technitium" {
  source = "./technitium"
}

module "tailscale" {
  source = "./tailscale"
}
