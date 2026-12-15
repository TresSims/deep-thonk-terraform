variable "technitium_server_url" {
  description = "server url for technitium"
  type        = string
}

variable "technitium_api_token" {
  description = "api token for accessing technitium"
  sensitive   = true
  ephemeral   = true
  type        = string
}

variable "tailscale_api_token" {
  description = "api token for accessing tailscale"
  sensitive   = true
  ephemeral   = true
  type        = string
}

variable "initial_password" {
  description = "new user initial password"
  type        = string
  sensitive   = true
}

variable "human_user_emails" {
  description = "Email addresses for OpenBao human users, keyed by username"
  type        = map(string)
  nullable    = false
}

variable "oidc_redirect_uris" {
  description = "Redirect URIs allowed for the OpenBao public OIDC client"
  type        = list(string)

  default = [
    # kubelogin / kubectl oidc-login (port is ignored for loopback URIs)
    "http://localhost/callback",
    "http://127.0.0.1/callback",

    # Homelab services
    "https://forgejo.deep-thonk.com/user/oauth2/deep-thonk-oidc/callback",
    "https://grafana.k8s.deep-thonk.com/login/generic_oauth",
  ]
}

variable "oidc_private_redirect_uris" {
  description = "Redirect URIs allowed for the OpenBao private OIDC client"
  type        = list(string)

  default = [
    # Wekan does not implement PKCE, so it uses the confidential client.
    "https://wekan.k8s.deep-thonk.com/_oauth/oidc",
    "https://taiga.k8s.deep-thonk.com/api/oidc/callback/"
  ]
}
