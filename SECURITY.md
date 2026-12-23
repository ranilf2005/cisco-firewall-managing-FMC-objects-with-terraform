# Security

This project automates changes to Cisco Secure Firewall Management Center (FMC). It is built for **labs, demos and workshops**. Read this before pointing it at any FMC.

## Built-in guardrails

| Guardrail | How |
|---|---|
| Plan before apply | `terraform plan` shows every create (`+`), update (`~`) and delete (`-`) before anything changes; `apply` asks for confirmation. |
| Scoped changes | Terraform changes only objects in its state; objects created elsewhere are never touched. |
| Name isolation | Every object name starts with `name_prefix`, so lab users cannot overwrite each other's objects. |
| Sensitive password | `fmc_password` is `sensitive = true` and is hidden from plan and apply output. |
| TLS verified by default | `fmc_insecure` defaults to `false`; the example file sets it to `true` only for the lab. |
| No secrets in Git | `terraform.tfvars`, state and plan files are git-ignored; CI fails if they are committed. |
| Pinned provider | Provider version constrained in `versions.tf` and locked in `.terraform.lock.hcl`. |

## Operator responsibilities

- Use a **dedicated FMC API user** with only the roles it needs, separate from GUI accounts.
- Keep credentials out of Git. Use the provided example files and the `.gitignore`; in production use a secrets manager, CI/CD secrets, `TF_VAR_fmc_password` or a vault, and a remote state backend with encryption and access control.
- **Certificate verification is on by default.** Turn it off only for lab FMCs with self-signed certificates.
- Run against a lab FMC first. Review the output and the pending changes in FMC before deploying to any FTD.
- Sanitize logs and screenshots (hostnames, IP addresses, IDs, usernames) before sharing.

## Reporting a vulnerability

Please **do not** open a public issue for security problems. Use GitHub's private vulnerability reporting ("Security" tab → "Report a vulnerability") on this repository. For vulnerabilities in Cisco products themselves, contact the Cisco PSIRT: <https://sec.cloudapps.cisco.com/security/center/resources/security_vulnerability_policy.html>.
