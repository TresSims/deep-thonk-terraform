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
