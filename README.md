# Azure Web Application – Terraform + Azure DevOps Assessment

## 1. Objective

This repository demonstrates a reusable Infrastructure as Code (IaC) and CI/CD design for a web application deployed to three Azure environments:

- Dev
- Pre-Prod
- Prod

The design uses:

- Azure App Service (Linux)
- Azure Key Vault
- Log Analytics Workspace
- Application Insights
- Terraform
- Azure DevOps YAML pipelines
- Azure DevOps Environments for approval gates
- Managed Identity + Key Vault RBAC
- Azure Storage remote Terraform state
- Production deployment slot + slot swap

The assessment is intentionally designed as an architecture/code exercise. The Azure resources do not have to be deployed for the submission to be useful.

## 2. Architecture

![alt text]

(<Untitled Diagram.drawio (2).png>)




Each environment has its own resource group, App Service, Key Vault and monitoring resources. This gives clear isolation while keeping the Terraform implementation reusable.

## 3. Terraform structure

```text
infra/
├── main.tf
├── providers.tf
├── variables.tf
├── locals.tf
├── outputs.tf
├── versions.tf
├── modules/
│   └── web-platform/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── env/
    ├── dev.tfvars
    ├── preprod.tfvars
    └── prod.tfvars
```

The module contains the common Azure platform implementation. Environment files contain only configuration such as:

- environment name
- App Service SKU
- App Service instance count
- naming prefix
- allowed inbound CIDRs
- slot configuration
- tags

This prevents copy/paste Terraform between environments.

## 4. Environment sizing

| Environment | App Service SKU | Instances | Production slot |
|---|---|---:|---|
| Dev | B1 | 1 | No |
| Pre-Prod | P1v3 | 2 | No |
| Prod | P2v3 | 3 | Yes |

The values are examples for the assessment and should be changed to match an organization's workload and budget.

## 5. Security design

### Managed Identity

The App Service receives a system-assigned managed identity. The identity receives the Azure RBAC role:

`Key Vault Secrets User`

The application therefore does not require a client secret to access Key Vault.

### Key Vault

Key Vault uses Azure RBAC rather than legacy access policies. The application receives only secret read access.

Secrets are referenced from App Service using Key Vault references:

```text
@Microsoft.KeyVault(VaultName=<vault>;SecretName=<secret>)
```

No secret value is committed to Git.

Terraform deliberately does **not** manage real secret values. Terraform `azurerm_key_vault_secret` stores the secret value in Terraform state, so putting production credentials into Terraform variables would create an unnecessary state exposure risk. Instead, secret values should be provisioned through a controlled secret-management process or pipeline using a secure secret source.

### Pipeline authentication

The recommended Azure DevOps service connection uses Workload Identity Federation (WIF). No long-lived Azure client secret is stored in the pipeline.

The service connection should be scoped to the smallest practical resource group/subscription and should not be granted to every pipeline.

## 6. Terraform state

Terraform state is stored remotely in an Azure Storage Account:

```text
Storage Account
  └── tfstate container
       ├── dev.terraform.tfstate
       ├── preprod.terraform.tfstate
       └── prod.terraform.tfstate
```

The storage account should be created by a one-time bootstrap process and protected with:

- private/network restrictions where practical
- Microsoft Entra authentication
- RBAC
- soft delete/versioning
- restricted access
- separate state keys per environment

Terraform's AzureRM backend supports Azure Blob state locking and consistency checking.

The repository does not contain `.tfstate` files.

## 7. Azure DevOps environments and approvals

The Terraform pipeline uses these Azure DevOps Environments:

- `dev-infra`
- `preprod-infra`
- `prod-infra`

Configure approval/checks in Azure DevOps:

1. Open **Pipelines > Environments**.
2. Create the three environments.
3. Add an approval check to `preprod-infra`.
4. Add one or more production approval/checks to `prod-infra`.
5. Optionally add branch-control checks so production can only deploy from the protected `main` branch.

The YAML references these environments. The approval policy itself is kept outside source code so an application developer cannot remove a production approval by changing YAML.

## 8. Promotion model

### Infrastructure

```text
Pull Request
   |
terraform fmt/validate
   |
Dev plan
   |
Dev apply
   |
Pre-Prod approval
   |
Pre-Prod plan/apply
   |
Prod approval
   |
Prod plan/apply
```

### Application

```text
Build
  |
Unit tests
  |
Package artifact
  |
Dev deployment
  |
Pre-Prod deployment
  |
Production staging slot
  |
Smoke test
  |
Approval/check
  |
Slot swap
```

The production application is first deployed to a staging slot. This allows validation without immediately changing production traffic. The final swap is the production release point.

## 9. Assumptions

- The three environments may be in the same Azure subscription or separate subscriptions. The service connections can be changed accordingly.
- The Terraform state storage account is provisioned separately from the workload Terraform stack.
- The application is a small Python Flask sample solely to demonstrate the deployment pipeline.
- Real production secrets are injected into Key Vault outside Git/Terraform state.
- Production certificate issuance is expected to use an enterprise CA or managed certificate process. The Terraform module contains an optional demo certificate resource but does not require a real certificate to be committed.
- Network integration is represented through optional App Service access restrictions. A production implementation can add VNet integration/private endpoints as a next step.

## 10. Scalability improvements

For a larger platform I would evolve this design by:

1. Splitting platform, networking and application stacks into separate Terraform states.
2. Introducing Azure Policy and policy-as-code.
3. Using private endpoints for Key Vault, Storage and monitoring where required.
4. Introducing reusable Azure DevOps YAML templates.
5. Adding static analysis with `tflint`, `tfsec`/Trivy and Checkov.
6. Adding unit/integration/security testing to the application pipeline.
7. Adding deployment rings/canary releases for high-risk production changes.
8. Using Azure Front Door/WAF for internet-facing workloads.
9. Sending platform and application logs to Log Analytics and Microsoft Sentinel.
10. Adding SLOs, alerts and dashboards through Application Insights/Azure Monitor.
11. Moving to separate subscriptions per environment where isolation/compliance requires it.

## 11. Important assessment discussion points

### Why modules + tfvars?

The module owns implementation. The environment files own configuration. This provides consistency while allowing Dev, Pre-Prod and Prod to have different capacity and security settings.

### Why Key Vault references?

The application receives a normal app setting while the secret value remains in Key Vault. App Service resolves the reference using its managed identity.

### Why WIF?

It removes the need for a long-lived Azure DevOps client secret and aligns the pipeline with modern Microsoft Entra authentication.

### Why separate state keys?

A state file is a security and concurrency boundary. Separating environments reduces accidental cross-environment changes and makes locking/promotion easier to reason about.

### Why production slot deployment?

It separates deployment from traffic cutover. The artifact can be deployed, warmed up and smoke-tested before the swap.

## 12. Suggested repository submission

Submit the repository with:

- `README.md`
- `infra/`
- `pipelines/`
- `app/`
- `scripts/`
- `.gitignore`

Do not commit:

- `.terraform/`
- `*.tfstate`
- `*.tfstate.*`
- `.tfplan`
- real credentials
- service-principal secrets
- certificates/private keys
