variable "initial_password" {
  description = "new user initial password"
  type        = string
  sensitive   = true
}

variable "human_user_emails" {
  description = "Email addresses for OpenBao human users, keyed by username"
  type        = map(string)
  nullable    = false

  validation {
    condition     = toset(keys(var.human_user_emails)) == toset(keys(local.users))
    error_message = "Provide an email address for each username defined in vault/users.tf."
  }

  validation {
    condition = alltrue([
      for email in values(var.human_user_emails) : can(regex("^[^\\s@]+@[^\\s@]+$", email))
    ])
    error_message = "Human user email addresses must contain a username and domain separated by @, with no whitespace."
  }
}

variable "oidc_redirect_uris" {
  description = "Redirect URIs allowed for the OpenBao public OIDC client"
  type        = list(string)
}

variable "oidc_private_redirect_uris" {
  description = "Redirect URIs allowed for the OpenBao private OIDC client"
  type        = list(string)
}
