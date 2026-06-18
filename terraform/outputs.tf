# outputs.tf
# Lightweight confirmation outputs so a network engineer can see what a run
# targeted without digging through state. No secrets are exposed here.

output "apic_target" {
  description = "APIC URL this configuration was applied to."
  value       = var.apic_url
}

output "environment" {
  description = "Logical environment this run targeted."
  value       = var.environment
}

output "managed_yaml_directories" {
  description = "YAML intent directories consumed for this run."
  value       = local.yaml_directories
}

output "lab_scope" {
  description = "Human-readable summary of the initial lab-scoped intent (documentation only; YAML is authoritative)."
  value       = local.lab_scope
}

# OPTIONAL: the netascode/nac-aci module may expose its own outputs (e.g. a
# parsed/normalized model). If your pinned version does, surface it here, e.g.:
#
# output "nac_model" {
#   description = "Normalized model produced by the NaC module."
#   value       = module.aci.model
# }
