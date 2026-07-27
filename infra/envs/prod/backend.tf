# Lab 2: keep this commented — state is LOCAL for your first apply.
# Lab 3: uncomment, create the state storage account, then `terraform init -migrate-state`.
#
# terraform {
#   backend "azurerm" {
#     resource_group_name  = "rg-heapp-tfstate"
#     storage_account_name = "sttfstateheapp"     # must be globally unique — adjust
#     container_name       = "tfstate"
#     key                  = "heapp/prod.tfstate"  # one key per environment
#     use_oidc             = true                 # no secrets, ever
#   }
# }
