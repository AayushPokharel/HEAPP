# networking — CONTRACT
# "Give me a VNet with these subnets, and NSGs enforcing least privilege between tiers."
# You implement main.tf in Lab 3. Do not change this interface without a PR discussion.

variable "environment" {
  type        = string
  description = "dev | uat | prod"
  validation {
    condition     = contains(["dev", "uat", "prod"], var.environment)
    error_message = "environment must be dev|uat|prod."
  }
}

variable "resource_group_name" {
  type        = string
  description = "RG the network lands in (created by the env root, not this module)."
}

variable "location" {
  type        = string
  description = "Azure region, e.g. eastus."
}

variable "address_space" {
  type        = string
  description = "VNet CIDR, e.g. 10.20.0.0/16."
}

variable "subnets" {
  type = map(object({
    cidr        = string
    delegate_to = optional(string) # e.g. Microsoft.Web/serverFarms for the App Service subnet
  }))
  description = "Keyed subnets. Expected keys: shared, web, data."
}

variable "tags" {
  type        = map(string)
  description = "The six mandatory tags. Enforced by the env root."
}
