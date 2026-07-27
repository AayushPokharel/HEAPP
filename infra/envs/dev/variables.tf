variable "environment" {
  type    = string
  default = "dev"
}
variable "location" {
  type    = string
  default = "eastus"
}
variable "location_short" {
  type    = string
  default = "eus"
}
variable "address_space" {
  type    = string
  default = "10.20.0.0/16"
}
variable "cost_centre" {
  type    = string
  default = "CC-4471"
}
variable "ssh_public_key" {
  type        = string
  description = "Your SSH public key for the Linux VM. Pass via -var or dev.tfvars (never commit a private key)."
}
