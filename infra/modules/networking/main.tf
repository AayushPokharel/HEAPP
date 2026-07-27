# networking — IMPLEMENTATION (Lab 3)
#
# Build the VNet, the keyed subnets, one NSG per non-shared tier, and the least-privilege
# rules between tiers. The web tier must reach the data tier on 1433 and nothing else.
#
# Reference solution lives in _solutions/modules/networking/main.tf — diff against it only
# AFTER you have attempted it. The learning is in the attempt.

# TODO(lab3): azurerm_virtual_network.main  — name vnet-heapp-${var.environment}, use var.address_space
# TODO(lab3): azurerm_subnet.this (for_each over var.subnets) — apply delegation when delegate_to set
# TODO(lab3): azurerm_network_security_group.web / .data
# TODO(lab3): azurerm_subnet_network_security_group_association for each
# TODO(lab3): the allow-web-to-sql outbound rule (see the Section 2 deck — the NSG rule you will get wrong)

# Placeholder so `terraform validate` on the empty scaffold does not error on missing resources.
# DELETE this locals block once you add the real resources above.
locals {
  _todo = "implement networking in Lab 3"
}
