#!/usr/bin/env bash
set -euo pipefail

# One-time bootstrap. Run with an identity authorized to create the
# resource group, storage account and role assignments.
#
# Replace values before use.

SUBSCRIPTION_ID="<subscription-id>"
LOCATION="centralindia"
RESOURCE_GROUP="rg-tfstate"
STORAGE_ACCOUNT="sttfstateREPLACE"
CONTAINER="tfstate"

az account set --subscription "$SUBSCRIPTION_ID"

az group create   --name "$RESOURCE_GROUP"   --location "$LOCATION"   --output none

az storage account create   --name "$STORAGE_ACCOUNT"   --resource-group "$RESOURCE_GROUP"   --location "$LOCATION"   --sku Standard_ZRS   --kind StorageV2   --min-tls-version TLS1_2   --allow-blob-public-access false   --https-only true   --output none

az storage account blob-service-properties update   --account-name "$STORAGE_ACCOUNT"   --resource-group "$RESOURCE_GROUP"   --enable-versioning true   --enable-delete-retention true   --delete-retention-days 30   --output none

az storage container create   --name "$CONTAINER"   --account-name "$STORAGE_ACCOUNT"   --auth-mode login   --output none

echo "Bootstrap complete."
echo "Grant the Azure DevOps WIF identity Storage Blob Data Contributor on the storage account."
