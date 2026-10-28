variable "vault_role_id" {
  type = string
}

variable "vault_secret_id" {
  type      = string
  sensitive = true
}

variable "gateway_fqdn" {
  type = string
}
