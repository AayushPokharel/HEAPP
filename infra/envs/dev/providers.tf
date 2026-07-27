provider "azurerm" {
  features {}
  # subscription_id comes from ARM_SUBSCRIPTION_ID (pipeline) or `az account set` (laptop).
  # In azurerm 4.x this must be explicit; we keep it env-driven so the same code runs in CI and locally.
}
