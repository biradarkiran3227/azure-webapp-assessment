terraform {
  required_version = ">= 1.7.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }

  # Backend configuration is intentionally supplied by the pipeline using
  # -backend-config files so environment state keys are explicit.
  backend "azurerm" {}
}
