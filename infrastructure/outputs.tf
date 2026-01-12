output "kms_role_ids" {
  description = "AppRole Role IDs per tenant"
  value = {
    for tenant, data in data.vault_approle_auth_backend_role_id.kms_role_id :
    tenant => data.role_id
  }
}
