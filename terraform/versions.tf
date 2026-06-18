# versions.tf
# Pins Terraform and provider versions for reproducible runs.

terraform {
  # Constraint: lab agent is expected to run Terraform 1.9.0.
  required_version = ">= 1.9.0"

  required_providers {
    aci = {
      source = "CiscoDevNet/aci"
      # ASSUMPTION: provider major version 2.x. The netascode/nac-aci module
      # (>= 0.9.0) targets the CiscoDevNet/aci 2.x provider line. Adjust if the
      # module release notes pin a different range.
      version = ">= 2.0.0"
    }
  }

  # NEXT STEP (not enabled for the first lab version):
  # Move state off the agent into a remote backend before this is shared or
  # promoted to test/prod. Local state does NOT persist between pipeline runs.
  #
  # backend "azurerm" {
  #   resource_group_name  = "rg-tfstate"
  #   storage_account_name = "sttfstateaci"
  #   container_name       = "tfstate"
  #   key                  = "aci-lab.tfstate"
  # }
}
