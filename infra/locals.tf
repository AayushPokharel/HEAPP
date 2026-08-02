# locals.tf
locals {
  # Consistent naming: <type>-<project>-<student>-<env>-<region>
  # `student` is what keeps every student's resources from colliding in the shared subscription.
  # The resource group name is the only one that must be unique subscription-wide; everything
  # created inside it (VNet, NSGs, NICs, VMs) is RG-scoped and so is safe even if names repeat.
  name_prefix = "${var.project}-${var.student}-${var.environment}-${var.location_short}"

  # Storage accounts and key vaults are GLOBALLY unique and length-limited (<= 24 chars).
  # Build a compact per-student token (<= 8 chars) and lean on random_string.suffix for the
  # remaining global uniqueness. Project is dropped here purely to stay under the length limit.
  student_token = substr(lower(var.student), 0, min(length(var.student), 8))

  # e.g. stalice-dev-<suffix>  -> "st" + token(<=8) + env(<=4) + suffix(6)  = <= 20 chars
  storage_account_name = "st${local.student_token}${var.environment}${random_string.suffix.result}"

  # e.g. kv-alice-dev-<suffix> -> "kv-" + token(<=8) + "-" + env(<=4) + "-" + suffix(6) = <= 23 chars
  key_vault_name = "kv-${local.student_token}-${var.environment}-${random_string.suffix.result}"

  common_tags = merge(
    {
      project     = var.project
      student     = var.student
      environment = var.environment
      managed_by  = "terraform"
      cost_center = "platform-engineering"
    },
    var.extra_tags
  )
}
