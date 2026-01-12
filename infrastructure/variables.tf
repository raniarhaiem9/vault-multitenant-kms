variable "vault_token" {
  description = "Vault root token"
  type        = string
  sensitive   = true
}

variable "tenants" {
  description = "List of tenant names"
  type        = list(string)
}
