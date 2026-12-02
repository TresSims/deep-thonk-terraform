module "vault" {
  source = "./vault"

  initial_password = var.initial_password
}

module "technitium" {
  source = "./technitium"
}

module "tailscale" {
  source = "./tailscale"
}
