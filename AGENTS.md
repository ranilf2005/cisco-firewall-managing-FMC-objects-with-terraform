# AGENTS.md

Guidance for AI coding assistants working in this repository.

## What this repo is
Terraform configuration that manages Cisco Secure Firewall Management Center (FMC) objects with the `CiscoDevNet/fmc` provider (v2), with a step-by-step lab guide (Part 2 of a Python / Terraform / Ansible series).

## Layout
- `terraform/versions.tf` – Terraform and provider version constraints.
- `terraform/provider.tf` – FMC connection (from variables only).
- `terraform/variables.tf` – inputs with validation; `fmc_password` is sensitive.
- `terraform/main.tf` – the objects (host, network, port, network group, `for_each` hosts).
- `terraform/outputs.tf` – object IDs.
- `docs/lab-guide.md` – step-by-step lab; keep it in sync with the code.

## Rules
- Never add credentials, `terraform.tfvars`, state or plan files.
- Keep `fmc_insecure` defaulting to `false`.
- Every object name must start with `var.name_prefix`.
- Run `terraform fmt -recursive`, `terraform validate` and `tflint`; update README, the guide and CHANGELOG.md with behavior changes.
