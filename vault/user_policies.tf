resource "vault_policy" "human_password_self_service" {
  name = "human-password-self-service"

  policy = <<EOT
path "auth/${vault_auth_backend.userpass.path}/users/{{identity.entity.aliases.${vault_auth_backend.userpass.accessor}.name}}/password" {
  capabilities = ["update"]
}
EOT
}
