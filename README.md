# aci-as-code

Cisco ACI as Code — a **safe, minimal lab** starter. Desired state lives in
YAML, Terraform renders it through the Network-as-Code (NaC) ACI module, and
Azure DevOps Pipelines deploys it to the APIC.

- **Source repo:** `ktay1215/aci-as-code` (GitHub, default branch `main`)
- **CI/CD:** Azure DevOps project `NetworkAutomationLab`, pipeline `aci-lab-pipeline`
- **Agent pool:** `self-hosted-aci` (must reach the APIC over the network)
- **Target APIC:** `https://eynaciapic01.kan.org.au`

---

## What it deploys (initial scope)

| Object         | Value             |
|----------------|-------------------|
| Environment    | `lab`             |
| Tenant         | `lab01`           |
| VRF            | `vrf-lab01`       |
| Bridge Domain  | `bd-app01`        |
| Subnet (GW)    | `10.20.110.1/24`  |

Intent file: [`data/tenants/lab01.nac.yaml`](data/tenants/lab01.nac.yaml)

---

## Repository layout

```
aci-as-code/
├── README.md
├── .gitignore
├── azure-pipelines.yml          # CI/CD: Validate -> Plan -> Apply
├── data/
│   └── tenants/
│       └── lab01.nac.yaml        # desired-state YAML (source of truth)
├── docs/
│   └── architecture.md
└── terraform/
    ├── versions.tf               # TF + provider pins
    ├── providers.tf              # aci provider (no secrets)
    ├── variables.tf              # inputs (password has no default)
    ├── main.tf                   # NaC module wiring
    └── terraform.tfvars.example  # local-run template
```

---

## How it works

1. You edit a YAML intent file under `data/`.
2. Commit and push to GitHub `main` (or open a PR).
3. Azure DevOps `aci-lab-pipeline` runs:
   - **Validate** — `terraform fmt -check`, `init` (no backend), `validate`.
   - **Plan** — `terraform plan -out=tfplan`, published as an artifact.
   - **Apply** — gated by the `aci-lab` environment approval, runs
     `terraform apply tfplan`.
4. The NaC module (`netascode/nac-aci/aci`) reads the YAML and creates the ACI
   objects via the `CiscoDevNet/aci` provider.

---

## One-time setup

### 1. GitHub
- Create repo `ktay1215/aci-as-code`, push this content, default branch `main`.

### 2. Azure DevOps — secret variable group
Create variable group **`aci-lab-secrets`** in project `NetworkAutomationLab`
(Pipelines → Library) with:

| Variable        | Secret? | Value                                  |
|-----------------|---------|----------------------------------------|
| `APIC_PASSWORD` | **Yes** | the APIC password for `terraform_admin`|

> Never commit the password. It is read at runtime as `TF_VAR_apic_password`.

### 3. Azure DevOps — environment + approval
- Create environment **`aci-lab`**.
- Add an **Approval** check so a human gates every `apply`.

### 4. Azure DevOps — agent pool
- Ensure pool **`self-hosted-aci`** has an online agent that can reach the APIC.
- **ASSUMPTION:** the agent has **Terraform 1.9.0** installed and on `PATH`.
  (If not, add the `TerraformInstaller@1` task to the pipeline — see comments
  in `azure-pipelines.yml`.)

### 5. Create the pipeline
- Pipelines → New → GitHub → select `ktay1215/aci-as-code` → existing YAML →
  `/azure-pipelines.yml`. Name it `aci-lab-pipeline`.

---

## Run it locally (optional, for a quick plan)

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars     # gitignored
export TF_VAR_apic_password='********'            # do NOT hardcode
terraform init
terraform plan
# terraform apply        # only against the lab APIC
```

---

## Notes & assumptions

- **State is local** in this first version. It does **not** persist between
  pipeline runs. Before sharing or promoting beyond the lab, switch to a remote
  backend (commented `azurerm` block in `terraform/versions.tf`).
- **`insecure = true`** disables APIC TLS verification — acceptable for lab,
  tighten for test/prod.
- **Username** is `terraform_admin` (from `variables.txt`). Change it in
  `azure-pipelines.yml` / `variables.tf` if your APIC account differs.
- **Provider/module versions** are pinned conservatively; see the assumption
  notes in `terraform/versions.tf` and `terraform/main.tf`.

## Growing to test / prod

Add `data/tenants/<env>...` YAML and per-environment pipeline stages +
environments (`aci-test`, `aci-prod`) with their own variable groups. The YAML
model and Terraform root stay the same; only inputs and approvals change. See
[`docs/architecture.md`](docs/architecture.md).
