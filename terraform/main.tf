# main.tf
# Single entry point. The Network-as-Code (NaC) ACI module reads the YAML intent
# under var.data_root and renders it into ACI provider resources. The root stays
# thin on purpose: desired state lives in YAML, not HCL.

module "aci" {
  source  = "netascode/nac-aci/aci"
  version = ">= 0.9.0"

  # ASSUMPTION (verify against your pinned module version):
  # The module consumes a list of directories to parse for intent files via
  # `yaml_directories`. If your >= 0.9.0 release instead expects explicit files,
  # swap the next line for:   yaml_files = local.yaml_files
  yaml_directories = local.yaml_directories

  # The module inherits the default `aci` provider from providers.tf.
  #
  # NOTE: if a future module version requires the provider be passed explicitly,
  # add:
  #   providers = { aci = aci }
}
