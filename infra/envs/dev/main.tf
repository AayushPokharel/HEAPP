# envs/dev — the composition root.
#
# Lab 2: write the WHOLE landing zone here as a monolith (RG, VNet, subnets, NSGs, 2 VMs,
#        App Service, storage, Key Vault). One file is fine for Lab 2 — the point is to make
#        the estate describable first.
#
# Lab 3: DELETE the monolith resources and replace them with module calls (below), plus a
#        moved.tf so the refactor destroys nothing.
#
# Lab 4: this same root gets composed for prod too and driven by the pipeline.

locals {
  base_tags = {
    environment   = var.environment
    workload      = "heapp"
    owner         = "platform-team"
    cost_centre   = var.cost_centre
    managed_by    = "terraform"
    auto_shutdown = "2100"
  }
}

# TODO(lab2): resource "azurerm_resource_group" "this" { ... }   (rg-heapp-${var.environment})
# TODO(lab2): the VNet, three subnets, NSGs, two VMs, App Service, storage, Key Vault.

# ---- Lab 3 composition (uncomment when you refactor into modules) ----
#
# data "azurerm_client_config" "current" {}
#
# module "networking" {
#   source              = "../../modules/networking"
#   environment         = var.environment
#   resource_group_name = azurerm_resource_group.this.name
#   location            = var.location
#   address_space       = var.address_space
#   subnets = {
#     shared = { cidr = "10.20.1.0/24" }
#     web    = { cidr = "10.20.2.0/24", delegate_to = "Microsoft.Web/serverFarms" }
#     data   = { cidr = "10.20.3.0/24" }
#   }
#   tags = local.base_tags
# }
#
# module "keyvault" {
#   source              = "../../modules/keyvault"
#   environment         = var.environment
#   resource_group_name = azurerm_resource_group.this.name
#   location            = var.location
#   tenant_id           = data.azurerm_client_config.current.tenant_id
#   tags                = local.base_tags
# }
#
# # SQL admin password: read from Key Vault (put there out-of-band), never a literal.
# data "azurerm_key_vault_secret" "sql_admin" {
#   name         = "heapp-sql-admin-password"
#   key_vault_id = module.keyvault.key_vault_id
# }
#
# module "compute" {
#   source              = "../../modules/compute"
#   environment         = var.environment
#   resource_group_name = azurerm_resource_group.this.name
#   location            = var.location
#   web_subnet_id       = module.networking.subnet_ids["web"]
#   data_subnet_id      = module.networking.subnet_ids["data"]
#   sql_admin_password  = data.azurerm_key_vault_secret.sql_admin.value
#   ssh_public_key      = var.ssh_public_key
#   tags                = local.base_tags
# }
#
# module "web" {
#   source              = "../../modules/web-app"
#   environment         = var.environment
#   resource_group_name = azurerm_resource_group.this.name
#   location            = var.location
#   web_subnet_id       = module.networking.subnet_ids["web"]
#   tags                = local.base_tags
# }
