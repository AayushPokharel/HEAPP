#!/usr/bin/env bash
# bootstrap-backend.sh — INSTRUCTOR, one-time. Create the shared Terraform state backend.
#
# The pipelines assume rg-heapp-tfstate / heapptfstate / tfstate already exist, but nothing can
# create the state store from within Terraform (chicken-and-egg). Run this ONCE against the class
# subscription before any student runs the terraform pipeline. Each student's state is isolated by
# a per-student KEY inside the shared container (heapp-<student>-<env>.tfstate), so one backend
# serves the whole class. Student resource groups are created by Terraform, not here.
set -euo pipefail

LOCATION="${LOCATION:-eastus}"
BACKEND_RG="${BACKEND_RG:-rg-heapp-tfstate}"
BACKEND_SA="${BACKEND_SA:-heapptfstate}"      # must be globally unique, 3-24 lowercase alnum
BACKEND_CONTAINER="${BACKEND_CONTAINER:-tfstate}"

say() { printf '\n\033[34m== %s ==\033[0m\n' "$1"; }
ok()  { printf '  \033[32m*\033[0m %s\n' "$1"; }

say "Subscription"
az account show --query '{name:name, id:id}' -o tsv | sed 's/^/  /'

say "Resource group for state ($BACKEND_RG)"
az group create -n "$BACKEND_RG" -l "$LOCATION" \
  --tags program=heapp purpose=tfstate managed_by=bootstrap -o none
ok "resource group ready"

say "Storage account ($BACKEND_SA)"
if ! az storage account show -n "$BACKEND_SA" -g "$BACKEND_RG" -o none 2>/dev/null; then
  az storage account create \
    -n "$BACKEND_SA" -g "$BACKEND_RG" -l "$LOCATION" \
    --sku Standard_LRS --kind StorageV2 \
    --min-tls-version TLS1_2 \
    --allow-blob-public-access false \
    --tags program=heapp purpose=tfstate -o none
fi
az storage account blob-service-properties update \
  --account-name "$BACKEND_SA" --enable-versioning true -o none
ok "storage account ready (blob versioning on, so a clobbered state is recoverable)"

say "Blob container ($BACKEND_CONTAINER)"
az storage container create \
  --name "$BACKEND_CONTAINER" --account-name "$BACKEND_SA" --auth-mode login -o none
ok "container ready"

say "Done"
cat <<INFO
  These names are what the terraform pipeline already expects:
    resource_group_name  = $BACKEND_RG
    storage_account_name = $BACKEND_SA
    container_name       = $BACKEND_CONTAINER
    key                  = heapp-<student>-<env>.tfstate   (set automatically per student)

  The 'heapp-azure' service connection's app registration needs Contributor at the SUBSCRIPTION
  scope: it must create each student's resource group AND read this storage account's keys for state.
INFO
