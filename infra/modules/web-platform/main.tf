data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "this" {
  name     = "rg-${var.name_prefix}"
  location = var.location
  tags     = var.tags
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = "law-${var.name_prefix}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  sku                 = "PerGB2018"
  retention_in_days   = var.environment == "prod" ? 90 : 30
  tags                = var.tags
}

resource "azurerm_application_insights" "this" {
  name                = "appi-${var.name_prefix}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  application_type    = "web"
  workspace_id        = azurerm_log_analytics_workspace.this.id
  retention_in_days   = var.environment == "prod" ? 90 : 30
  tags                = var.tags
}

resource "azurerm_key_vault" "this" {
  name                       = substr(replace("kv-${var.name_prefix}", "_", "-"), 0, 24)
  location                   = azurerm_resource_group.this.location
  resource_group_name        = azurerm_resource_group.this.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true

  soft_delete_retention_days = 90
  purge_protection_enabled   = var.environment == "prod"

  public_network_access_enabled = true

  tags = var.tags
}

resource "azurerm_service_plan" "this" {
  name                = "asp-${var.name_prefix}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  os_type             = "Linux"
  sku_name            = var.app_service_sku

  worker_count = var.worker_count

  tags = var.tags
}

resource "azurerm_linux_web_app" "this" {
  name                = "app-${var.name_prefix}"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  service_plan_id     = azurerm_service_plan.this.id

  https_only = true

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on                         = var.app_service_sku != "B1"
    minimum_tls_version               = "1.2"
    ftps_state                        = "Disabled"
    health_check_path                 = "/health"
    http2_enabled                     = true
    application_stack {
      python_version = "3.12"
    }

    app_command_line = "bash startup.sh"

    dynamic "ip_restriction" {
      for_each = var.allowed_ip_cidrs
      content {
        name       = "allow-${ip_restriction.key + 1}"
        priority   = 100 + ip_restriction.key
        action     = "Allow"
        ip_address = ip_restriction.value
      }
    }

    # Default deny only when explicit allow-list entries were supplied.
    dynamic "ip_restriction" {
      for_each = length(var.allowed_ip_cidrs) > 0 ? [1] : []
      content {
        name     = "deny-all"
        priority = 65000
        action   = "Deny"
        ip_address = "0.0.0.0/0"
      }
    }
  }

  app_settings = {
    "APP_ENV"                       = var.environment
    "APPLICATIONINSIGHTS_CONNECTION_STRING" = azurerm_application_insights.this.connection_string
    "WEBSITE_RUN_FROM_PACKAGE"      = "1"

    # Secret value stays in Key Vault. App Service resolves this reference
    # with its managed identity.
    "SAMPLE_API_KEY" = "@Microsoft.KeyVault(VaultName=${azurerm_key_vault.this.name};SecretName=sample-api-key)"
  }

  sticky_settings {
    app_setting_names = [
      "APP_ENV",
      "SAMPLE_API_KEY"
    ]
  }

  tags = var.tags
}

resource "azurerm_role_assignment" "app_key_vault_secrets_user" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_linux_web_app.this.identity[0].principal_id
}

resource "azurerm_key_vault_certificate" "demo" {
  count        = var.create_demo_certificate ? 1 : 0
  name         = "demo-tls"
  key_vault_id = azurerm_key_vault.this.id

  certificate_policy {
    issuer_parameters {
      name = "Self"
    }

    key_properties {
      exportable = true
      key_size   = 2048
      key_type   = "RSA"
      reuse_key  = true
    }

    lifetime_action {
      action {
        action_type = "AutoRenew"
      }

      trigger {
        days_before_expiry = 30
      }
    }

    secret_properties {
      content_type = "application/x-pkcs12"
    }

    x509_certificate_properties {
      key_usage = [
        "digitalSignature",
        "keyEncipherment"
      ]

      subject            = "CN=demo.invalid"
      validity_in_months = 12

      extended_key_usage {
        oid = "1.3.6.1.5.5.7.3.1"
      }
    }
  }
}

resource "azurerm_linux_web_app_slot" "staging" {
  count          = var.enable_production_slot ? 1 : 0
  name           = "staging"
  app_service_id = azurerm_linux_web_app.this.id

  https_only = true

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on           = true
    minimum_tls_version = "1.2"
    ftps_state          = "Disabled"
    health_check_path   = "/health"

    application_stack {
      python_version = "3.12"
    }
  }

  app_settings = {
    "APP_ENV"                       = var.environment
    "APPLICATIONINSIGHTS_CONNECTION_STRING" = azurerm_application_insights.this.connection_string
    "WEBSITE_RUN_FROM_PACKAGE"      = "1"
    "SAMPLE_API_KEY"                = "@Microsoft.KeyVault(VaultName=${azurerm_key_vault.this.name};SecretName=sample-api-key)"
  }

  tags = merge(var.tags, { Slot = "staging" })
}

resource "azurerm_role_assignment" "staging_key_vault_secrets_user" {
  count                = var.enable_production_slot ? 1 : 0
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_linux_web_app_slot.staging[0].identity[0].principal_id
}
