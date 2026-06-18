# variables.tf
# Input variables for the APIC connection and the YAML-driven data model.
# Non-sensitive values have safe lab defaults. The password has NO default and
# must be provided at runtime (TF_VAR_apic_password <- Azure DevOps APIC_PASSWORD).

variable "apic_url" {
  description = "APIC controller URL (https://...)."
  type        = string
  default     = "https://eynaciapic01.kan.org.au"

  validation {
    condition     = can(regex("^https://", var.apic_url))
    error_message = "apic_url must start with https://."
  }
}

variable "apic_username" {
  description = "APIC username Terraform authenticates with."
  type        = string
  # Per variables.txt. The effective value normally comes from the pipeline
  # variable TF_VAR_apic_username (also set to terraform_admin) — keep aligned.
  default = "terraform_admin"

  validation {
    condition     = length(trimspace(var.apic_username)) > 0
    error_message = "apic_username must not be empty."
  }
}

variable "apic_password" {
  description = "APIC password. Provided at runtime via TF_VAR_apic_password (Azure DevOps secret APIC_PASSWORD). Never set a default; never commit it."
  type        = string
  sensitive   = true
  # No default on purpose — a missing value should fail fast.

  validation {
    condition     = length(var.apic_password) > 0
    error_message = "apic_password must be supplied (e.g. export TF_VAR_apic_password=... or the APIC_PASSWORD pipeline secret)."
  }
}

variable "apic_insecure" {
  description = "Skip APIC TLS certificate verification. true is acceptable for the lab; tighten for test/prod."
  type        = bool
  default     = true
}

variable "data_root" {
  description = "Path (relative to the Terraform root) to the directory tree of Network-as-Code YAML intent files."
  type        = string
  default     = "../data"
}

variable "environment" {
  description = "Logical environment this root targets. Drives future per-env separation (lab/test/prod)."
  type        = string
  default     = "lab"

  validation {
    condition     = contains(["lab", "test", "prod"], var.environment)
    error_message = "environment must be one of: lab, test, prod."
  }
}
