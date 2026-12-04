resource "vault_policy" "kv_admin" {
  name = "kubernetes_admin"
  policy = <<EOT

path "*" {
  capabilities = ["create", "read", "update", "list"]
}
EOT
}

resource "vault_identity_group_policies" "admins" {
  group_id  = vault_identity_group.user_groups["admins"].id
  policies  = [vault_policy.kv_admin.name]
  exclusive = true
}
