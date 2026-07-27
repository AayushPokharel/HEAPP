# web-app — CONTRACT
# "Give me an App Service (Linux) VNet-integrated into the web subnet."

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
  type        = string
  description = "Delegated subnet for VNet integration."
}
variable "sku_name" {
  type    = string
  default = "P0v3"
}
variable "tags" {
  type = map(string)
}
