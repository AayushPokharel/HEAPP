# keyvault — CONTRACT
# "Give me a vault with RBAC authorization and public access disabled."

variable "environment" {
  type = string
}
variable "resource_group_name" {
  type = string
}
variable "location" {
  type = string
}
variable "tenant_id" {
  type        = string
  description = "Entra ID tenant for the vault."
}
variable "tags" {
  type = map(string)
}
