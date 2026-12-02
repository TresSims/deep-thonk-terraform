locals {
  users = toset([
    {
      username = "tres"
    },
    {
      username = "nicole"
    }
  ])
}

resource "vault_userpass_auth_backend_user" "humans" {
  for_each = { for user in local.users : user.username => user }

  mount               = vault_auth_backend.userpass.path
  username            = each.value.username
  password_wo         = var.initial_password
  password_wo_version = 1
}
