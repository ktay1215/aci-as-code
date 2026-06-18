# providers.tf
# Configures the Cisco ACI provider. All values come from variables so that
# NOTHING sensitive is committed. The password is injected at runtime via the
# TF_VAR_apic_password environment variable (sourced from the Azure DevOps
# secret variable APIC_PASSWORD).

provider "aci" {
  url      = var.apic_url
  username = var.apic_username
  password = var.apic_password
  insecure = var.apic_insecure
}
