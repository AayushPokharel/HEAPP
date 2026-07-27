# envs/prod — identical composition to dev. The ONLY differences live in prod.tfvars
# (address space, and later: AKS node counts/zones/spot). If prod grows a resource block
# dev lacks, dev has stopped testing prod — push the difference into a variable instead.
#
# Lab 4: copy the module-composition block from dev/main.tf here, or (better) factor the
# composition into a shared local module both envs call. Start by copying; refactor when
# the duplication actually hurts.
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
