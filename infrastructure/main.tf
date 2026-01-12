# Tenant Setup: Map of tenants

locals {
  tenants_map = { for name in var.tenants_list : name => name }
}

# Transit Engine Mount per Tenant

resource "vault_mount" "tenant_transit" {
  for_each    = local.tenants_map
  path        = "${each.key}-transit-engine"
  type        = "transit"
  description = "Transit secrets engine for tenant ${each.key}"
}

# Least-Privilege Policies per Tenant

resource "vault_policy" "tenant_kms_policy" {
  for_each = local.tenants_map
  name     = "${each.key}-kms-policy"

  policy = <<POLICY
path "${vault_mount.tenant_transit[each.key].path}/encrypt/*" {
  capabilities = ["update"]
}

path "${vault_mount.tenant_transit[each.key].path}/decrypt/*" {
  capabilities = ["update"]
}
POLICY
}

# AppRole Auth Setup

resource "vault_auth_backend" "tenant_approle" {
  type = "approle"
  path = "approle"
}

resource "vault_approle_auth_backend_role" "tenant_kms_role" {
  for_each       = local.tenants_map
  role_name      = "${each.key}-tenant-kms-role"
  backend        = vault_auth_backend.tenant_approle.path
  token_policies = [vault_policy.tenant_kms_policy[each.key].name]

  secret_id_ttl = "1h"
  token_ttl     = "1h"
  token_max_ttl = "2h"
}


# Fetch AppRole Role IDs

data "vault_approle_auth_backend_role_id" "tenant_role_ids" {
  for_each  = local.tenants_map
  backend   = vault_auth_backend.tenant_approle.path
  role_name = vault_approle_auth_backend_role.tenant_kms_role[each.key].role_name
}
