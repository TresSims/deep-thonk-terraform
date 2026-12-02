variable "initial_password" {
  description = "new user initial password"
  type        = string
  sensitive   = true
}

variable "oidc_redirect_uris" {
  description = "Redirect URIs allowed for the OpenBao public OIDC client"
  type        = list(string)
}
