# compute — CONTRACT
# "Give me the two HEAPP VMs (one Linux, one Windows) on the web/data subnets, no inline secrets."

variable "environment" {
  type = string
}
variable "resource_group_name" {
  type = string
}
variable "location" {
  type = string
}
variable "web_subnet_id" {
  type = string
}
variable "data_subnet_id" {
  type = string
}
variable "admin_username" {
  type    = string
  default = "heappadmin"
}

# The SQL admin password is fetched by the ENV ROOT from Key Vault and passed in.
# It must never be a literal in any .tf file (Section 3). Marked sensitive so it is
# hidden from console output — note that this does NOT keep it out of state.
variable "sql_admin_password" {
  type      = string
  sensitive = true
}

variable "ssh_public_key" {
  type        = string
  description = "Public key for the Linux VM."
}
variable "vm_size" {
  type    = string
  default = "Standard_D2s_v5"
}
variable "tags" {
  type = map(string)
}
