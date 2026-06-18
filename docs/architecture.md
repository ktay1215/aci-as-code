# Architecture — ACI as Code (Lab)

## Goal

Manage Cisco ACI configuration as code with a model a network engineer can read
at a glance: **YAML describes intent, Terraform makes it real, a pipeline gates
the change.**

## High-level flow

```
 Engineer edits YAML
        │
        ▼
 GitHub (ktay1215/aci-as-code, branch: main)
        │  push / PR
        ▼
 Azure DevOps Pipeline  (aci-lab-pipeline, pool: self-hosted-aci)
   ┌───────────┐   ┌──────────┐   ┌─────────────────────────┐
   │ Validate  │──▶│  Plan    │──▶│ Apply (env: aci-lab,    │
   │ fmt/valid │   │ -out plan│   │ approval gate)          │
   └───────────┘   └──────────┘   └────────────┬────────────┘
                                               │ terraform apply
                                               ▼
                          netascode/nac-aci/aci  (NaC module)
                                               │ renders YAML -> resources
                                               ▼
                          CiscoDevNet/aci provider (REST)
                                               │ HTTPS (insecure=true)
                                               ▼
                          APIC  https://eynaciapic01.kan.org.au
                                  Tenant lab01 / VRF / BD / Subnet
```

## Components

| Layer            | Choice                          | Why                                            |
|------------------|---------------------------------|------------------------------------------------|
| Source of truth  | YAML (`data/tenants/*.nac.yaml`)| Human-readable intent; diff-friendly reviews   |
| Renderer         | `netascode/nac-aci/aci` module  | Maps NaC YAML schema → ACI resources           |
| Provider         | `CiscoDevNet/aci`               | Official Terraform provider for APIC REST API   |
| Orchestration    | Azure DevOps Pipelines          | Validate → Plan → gated Apply                   |
| Runner           | Self-hosted agent `self-hosted-aci` | Has network reachability to the APIC        |
| Repo             | GitHub `ktay1215/aci-as-code`   | Version control + PR review                     |

## Data model

The NaC YAML is keyed under a top-level `apic:` object. Tenant-scoped resources
are nested so the hierarchy mirrors ACI itself:

```
apic
└── tenants[]
    ├── vrfs[]
    └── bridge_domains[]
        └── subnets[]
```

This keeps the first version **tenant-scoped** (no fabric/access policies),
which is the safe place to start.

## Security model

- **No secrets in git.** The APIC password lives only in the Azure DevOps
  secret variable group `aci-lab-secrets` as `APIC_PASSWORD`, injected at
  runtime as `TF_VAR_apic_password`.
- **Human gate on apply.** The `aci-lab` environment approval means no change
  reaches the APIC without a person clicking approve.
- **TLS:** `insecure = true` for the lab (self-signed APIC cert). Tighten for
  higher environments.

## Known limitations (first version, by design)

1. **Local Terraform state** — not persisted across runs. Migrate to a remote
   backend (`azurerm`) before this is shared or promoted. See `versions.tf`.
2. **Single environment** — only `lab`. The structure is ready to fan out.
3. **Minimal scope** — one tenant, VRF, BD, subnet. No EPGs, contracts, L3Outs,
   or access policies yet.

## Path to test / prod

```
data/
└── tenants/
    ├── lab01.nac.yaml
    ├── test01.nac.yaml      # later
    └── prod01.nac.yaml      # later
```

- Add per-environment **variable groups** (`aci-test-secrets`, …) and
  **environments** (`aci-test`, `aci-prod`) each with their own approvals.
- Add matching pipeline stages, or parameterize one pipeline by environment.
- Introduce a **remote state backend** and per-environment state keys.
- Expand the YAML schema (EPGs, contracts, L3Outs) incrementally — the
  Terraform root and module wiring stay unchanged.

## Assumptions to verify

- `netascode/nac-aci/aci >= 0.9.0` accepts `yaml_directories`. If your pinned
  version differs, confirm the input variable name (`yaml_directories` vs
  `yaml_files`) against that release's docs.
- The `CiscoDevNet/aci` provider version resolved by the module matches the
  `>= 2.0.0` constraint in `versions.tf`.
- The self-hosted agent has Terraform 1.9.0 and outbound HTTPS to the APIC.
