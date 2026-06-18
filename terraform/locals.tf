# locals.tf
# Derived values. Keeps main.tf thin and centralizes the YAML-driven wiring so
# the data model can grow without touching the module call.

locals {
  # Directory tree the NaC module recursively parses for *.yaml / *.yml intent.
  yaml_directories = [var.data_root]

  # Explicit single-file list for the current minimal scope. Useful if you
  # prefer the module's `yaml_files` input (see main.tf) instead of directories.
  yaml_files = [
    "${var.data_root}/tenants/lab01.nac.yaml",
  ]

  # Reference values for the initial lab scope (surfaced via outputs.tf).
  # These document intent; the authoritative desired state is the YAML file.
  lab_scope = {
    environment   = var.environment # "lab"
    tenant        = "lab01"
    vrf           = "vrf-lab01"
    bridge_domain = "bd-app01"
    subnet        = "10.20.110.1/24"
    intent_file   = "${var.data_root}/tenants/lab01.nac.yaml"
  }
}
