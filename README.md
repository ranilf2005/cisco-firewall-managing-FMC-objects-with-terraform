# Secure Firewall: Managing FMC Objects with Terraform — create, update, detect drift and destroy as code

[![CI](https://github.com/ranilf2005/cisco-firewall-managing-FMC-objects-with-terraform/actions/workflows/ci.yml/badge.svg)](https://github.com/ranilf2005/cisco-firewall-managing-FMC-objects-with-terraform/actions/workflows/ci.yml)
[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](./LICENSE)
[![Terraform](https://img.shields.io/badge/Terraform-1.6%2B-7B42BC?logo=terraform&logoColor=white)](https://developer.hashicorp.com/terraform)
[![CiscoDevNet/fmc](https://img.shields.io/badge/provider-CiscoDevNet%2Ffmc%20v2-049fd9?logo=cisco)](https://registry.terraform.io/providers/CiscoDevNet/fmc/latest)
[![Contributor Covenant](https://img.shields.io/badge/Contributor%20Covenant-2.1-4baaaa.svg)](./CODE_OF_CONDUCT.md)

Terraform configuration that manages **Cisco Secure Firewall Management Center (FMC)** objects with the official **`CiscoDevNet/fmc`** provider. You describe the objects for a simple web application, then create, update, detect drift, scale out with `for_each` and destroy them. Everything you need is in this repository: the configuration in [`terraform/`](./terraform), an example variables file and a step-by-step [lab guide](./docs/lab-guide.md). This is **Part 2** of a three-part series ([Python](https://github.com/ranilf2005/cisco-firewall-automation-with-python), Terraform, [Ansible](https://github.com/ranilf2005/cisco-firewall-ansible-automation-with-FMC)).

> [!WARNING]
> **Lab and learning use only.** Run this against a lab FMC. Review every `terraform plan` before you apply, and follow your change-control process.

```mermaid
flowchart LR
  code[/"*.tf files<br/>desired state"/] --> tf{{"Terraform"}}
  state[("terraform.tfstate<br/>what Terraform manages")] <--> tf
  tf -- "CiscoDevNet/fmc provider<br/>(REST API)" --> fmc[("FMC<br/>actual state")]
  fmc -. "refresh: read current values" .-> tf
```

**Status:** `1.2.0` · Beta · for labs, demos and workshops — not production. Tested with FMC 7.6 and provider `CiscoDevNet/fmc` v2.8.

## Use Case

**Problem.** Objects created by hand drift over time, are hard to review, and are hard to remove cleanly.

**Solution.** Declare the objects in code. Terraform compares the code with FMC, shows a plan, makes only the needed changes, flags manual changes as drift, and removes exactly what it created.

| What you build | Type | Value | Resource |
|---|---|---|---|
| `<PREFIX>_WEB01` | Host | `10.50.10.11` | `fmc_host.web01` |
| `<PREFIX>_APP_SUBNET` | Network | `10.50.10.0/24` | `fmc_network.app_subnet` |
| `<PREFIX>_HTTP` | Port | `TCP/80` | `fmc_port.http` |
| `<PREFIX>_WEB_SERVERS` | Network group | all web servers | `fmc_network_group.web_servers` |
| `<PREFIX>_WEB02`, `_WEB03`, … | Host | from `web_servers` map | `fmc_host.web_servers[...]` |

**Benefits to the organisation**
- Firewall objects reviewed and versioned like any other code.
- Drift detection: every `plan` is an audit of manual changes.
- Clean, complete removal of lab or temporary objects.

**Challenges solved during development**
- Dependency ordering: the network group references host IDs, so Terraform creates it last automatically.
- Multi-user labs: `name_prefix` keeps each student's objects separate on a shared FMC.
- Scaling with data, not code: one `for_each` block plus a map adds any number of servers.

**Ideas that would extend this**
- Access control policy and rules as code (`fmc_access_control_policy`, `fmc_access_rules`).
- A remote state backend with locking for teams.
- A scheduled `terraform plan` pipeline that alerts on drift.

## Installation

### Prerequisites

| Requirement | Notes |
|---|---|
| Cisco Secure Firewall Management Center | 7.x with REST API enabled (tested with 7.6) |
| FMC API user | Dedicated account with rights to create and delete objects |
| Terraform | 1.6 or later (or OpenTofu) |
| Network access | HTTPS to FMC; HTTPS to the Terraform Registry for `terraform init` |

### 1. Clone the repository

```bash
git clone https://github.com/ranilf2005/cisco-firewall-managing-FMC-objects-with-terraform.git
cd cisco-firewall-managing-FMC-objects-with-terraform/terraform
```

### 2. Provide your variables

```bash
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars: fmc_url, fmc_username, fmc_password, name_prefix
# fmc_insecure = true only for a lab FMC with a self-signed certificate
```

Or keep the password out of files: `export TF_VAR_fmc_password='...'`.

### 3. Initialize and validate

```bash
terraform init
terraform validate
```

### 4. Preview (read-only)

```bash
terraform plan
```

## Configuration

| Variable | Default | Purpose |
|---|---|---|
| `fmc_url` | — (required) | FMC base URL, must be `https://` |
| `fmc_username` | — (required) | API user |
| `fmc_password` | — (required, sensitive) | API password |
| `fmc_insecure` | `false` | Skip TLS verification (lab only) |
| `name_prefix` | `TF_LAB` | Prefix for every object name |
| `web_servers` | `{}` | Extra web servers: `NAME => IPv4` |

## Usage

| Step | Command | What happens |
|---|---|---|
| Preview | `terraform plan` | Shows `+` create, `~` update, `-` delete, `-/+` replace |
| Create | `terraform apply` | Creates the 4 objects after you type `yes` |
| Update | edit `port = "8080"` → `terraform apply` | 1 object updated in place |
| Drift | edit WEB01 description in the FMC GUI → `terraform plan` → `terraform apply` | Manual change detected and reverted |
| Scale | uncomment `web_servers` → `terraform apply` | 2 hosts added, group updated |
| Clean up | `terraform destroy` | Removes everything Terraform created, nothing else |

**Rollback:** `terraform destroy` removes exactly what Terraform created. To remove one object, delete its block (or entry in `web_servers`) and `terraform apply`.

Useful extras: `terraform state list`, `terraform output`, `terraform fmt`, and `terraform plan -out=tfplan` followed by `terraform apply tfplan` to apply exactly what you reviewed.

These objects are not used by any access rule, so no deployment to the FTD is needed.

### Running the checks

```bash
cd terraform
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
tflint --init && tflint
```

## Project structure

```
.github/                  CI workflow and issue templates
LICENSES/                 License texts (REUSE/SPDX)
docs/
  lab-guide.md            Step-by-step lab
  REFERENCES.md           Cisco and provider documentation
  images/                 Screenshots for the guide
terraform/
  versions.tf             Terraform + provider versions
  provider.tf             FMC connection (from variables)
  variables.tf            Inputs with validation
  main.tf                 The objects
  outputs.tf              Object IDs
  terraform.tfvars.example  Template for your values
  .tflint.hcl             Linter settings
AGENTS.md, CHANGELOG.md, CODE_OF_CONDUCT.md, CONTRIBUTING.md,
LICENSE, NOTICE, SECURITY.md
```

## Documentation

- [Lab guide](./docs/lab-guide.md) — full walkthrough with expected plans
- [CiscoDevNet/fmc provider documentation](https://registry.terraform.io/providers/CiscoDevNet/fmc/latest/docs)
- [References](./docs/REFERENCES.md) — including how to check the resources your provider version supports
- [Security](./SECURITY.md)

## Related Sandbox

- [Cisco DevNet Sandbox](https://developer.cisco.com/site/sandbox/) — search for "Secure Firewall" / "FMC".
- [Cisco Modeling Labs](https://developer.cisco.com/modeling-labs/) — build your own FMC/FTD lab.
- Companion repos: [Python](https://github.com/ranilf2005/cisco-firewall-automation-with-python) (Part 1) and [Ansible](https://github.com/ranilf2005/cisco-firewall-ansible-automation-with-FMC) (Part 3).

## Links to DevNet Learning Labs

- [Cisco Secure Firewall on DevNet](https://developer.cisco.com/secure-firewall/)
- [DevNet Learning Labs](https://developer.cisco.com/learning/)

## Known issues

- State is stored locally (`terraform.tfstate`). Use a remote, encrypted backend for teams.
- Object names must be unique on FMC; if `apply` reports a duplicate name, change `name_prefix`.
- The FMC object list in the GUI is paged — use the **Filter** box with your prefix to find objects.
- `.terraform.lock.hcl` is generated by your first `terraform init`; commit it to pin the provider.

## Getting help

- Bugs and questions: [GitHub Issues](https://github.com/ranilf2005/cisco-firewall-managing-FMC-objects-with-terraform/issues/new/choose)
- Provider issues: [CiscoDevNet/terraform-provider-fmc](https://github.com/CiscoDevNet/terraform-provider-fmc/issues)

## Getting involved

Contributions are welcome — see [CONTRIBUTING.md](./CONTRIBUTING.md). All participants are expected to follow the [Code of Conduct](./CODE_OF_CONDUCT.md).

## Credits and references

- **Author:** Ranil Fernando
- Inspired by the [Code Exchange repo template](https://github.com/CiscoDevNet/code-exchange-repo-template)
- Built on [CiscoDevNet/terraform-provider-fmc](https://github.com/CiscoDevNet/terraform-provider-fmc)

## Licensing info

This code is licensed under the Apache License, Version 2.0. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE).

Copyright 2026 Cisco Systems, Inc. and its affiliates.

Third-party tools are invoked, not redistributed: Terraform CLI (BUSL-1.1) or OpenTofu (MPL-2.0), the CiscoDevNet/fmc provider (MPL-2.0), TFLint (MPL-2.0).

## Disclaimer

This is an independent community project. It is **not** an official Cisco product, is **not** supported by Cisco TAC, and comes with no Cisco warranty. It is intended for lab, demo and enablement use. Review [SECURITY.md](./SECURITY.md) before running it against any FMC.

Cisco, Cisco Secure Firewall, Firewall Management Center, Firepower Threat Defense and Cisco Modeling Labs are trademarks or registered trademarks of Cisco Systems, Inc.
