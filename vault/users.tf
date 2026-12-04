locals {
  # Group names here become the `groups` claim in OIDC tokens, so downstream
  # applications can use them for authorization.
  users = {
    tres = {
      groups       = ["admins", "users"]
      organization = "sims.family"
    }
    nicole = {
      groups       = ["users"]
      organization = "sims.family"
    }
  }

  groups = toset(flatten([for user in values(local.users) : user.groups]))
}

resource "vault_userpass_auth_backend_user" "humans" {
  for_each = local.users

  mount               = vault_auth_backend.userpass.path
  username            = each.key
  password_wo         = var.initial_password
  password_wo_version = 1
}

# Pre-create the identity entity and alias for each userpass user. This gives
# each user a stable entity ID before their first login, which lets us manage
# group membership (and therefore OIDC group claims) in Terraform.
resource "vault_identity_entity" "humans" {
  for_each = local.users

  name = each.key
  policies = [
    vault_policy.human_password_self_service.name,
    vault_policy.chezmoi_human.name,
  ]

  metadata = {
    email        = var.human_user_emails[each.key]
    organization = each.value.organization
  }
}

resource "vault_identity_entity_alias" "humans" {
  for_each = local.users

  name           = each.key
  canonical_id   = vault_identity_entity.humans[each.key].id
  mount_accessor = vault_auth_backend.userpass.accessor
}

resource "vault_identity_group" "user_groups" {
  for_each = local.groups

  name = each.key
  type = "internal"

  # Policies are attached in policy.tf via vault_identity_group_policies.
  external_policies = true

  member_entity_ids = [
    for username, user in local.users :
    vault_identity_entity.humans[username].id
    if contains(user.groups, each.key)
  ]
}
