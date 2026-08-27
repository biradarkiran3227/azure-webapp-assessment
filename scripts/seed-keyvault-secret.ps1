param(
    [Parameter(Mandatory=$true)]
    [string]$VaultName,

    [Parameter(Mandatory=$true)]
    [string]$SecretName = "sample-api-key",

    [Parameter(Mandatory=$true)]
    [string]$SecretValue
)

$ErrorActionPreference = "Stop"

Write-Host "Writing secret '$SecretName' to Key Vault '$VaultName'."
az keyvault secret set `
    --vault-name $VaultName `
    --name $SecretName `
    --value $SecretValue `
    --output none

Write-Host "Secret created/updated successfully."
