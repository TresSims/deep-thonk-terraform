resource "vault_auth_backend" "approle" {
  type = "approle"
}

resource "vault_auth_backend" "userpass" {
  type        = "userpass"
  description = "Username and password authentication"
}
