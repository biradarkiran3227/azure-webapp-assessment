# Azure DevOps setup notes

Replace these placeholders in the YAML before use:

- `sc-azure-platform-wif`
- `sttfstateREPLACE`

The service connection should use Workload Identity Federation.

Create Azure DevOps Environments:

- dev-infra
- preprod-infra
- prod-infra
- dev-app
- preprod-app
- prod-app-staging
- prod-app-swap

Recommended checks:

- `preprod-infra`: manual approval + branch control
- `prod-infra`: production approval + branch control
- `prod-app-staging`: optional CAB/change approval
- `prod-app-swap`: mandatory production approval + branch control

The checks are configured in Azure DevOps rather than stored in YAML, which prevents a developer from removing the production gate by changing the pipeline file.
