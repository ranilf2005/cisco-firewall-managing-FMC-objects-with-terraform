# Changelog

All notable changes to this project are documented here. Format based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow [Semantic Versioning](https://semver.org/).

## [1.1.0] – 2026-12-23

### Changed
- Minimum Terraform version raised to 1.6, as in the dCloud starter kit.
- README and lab guide reference the starter kit's `terraform/` folder; added rollback notes and how to check provider resource support.

### Added
- `docs/REFERENCES.md`.

### Removed
- The uploaded `secure-firewall-automation-starter/` copy. Its `terraform/` folder was an earlier placeholder (commented-out resource); the lab objects here supersede it. The Python and Ansible parts live in their own repos.

## [1.0.0] – 2026-12-23

### Added
- Terraform configuration for FMC objects with `CiscoDevNet/fmc` v2: host, network, port, network group, and `for_each` web servers.
- Input validation (`https://` URL, `name_prefix` format, IPv4 web servers); sensitive password; `fmc_insecure` off by default.
- Lab guide (`docs/lab-guide.md`) for the dCloud Secure Firewall Automation lab, Part 2.
- CI: `terraform fmt`, `validate`, TFLint, state/tfvars commit check.
- Compliance files: LICENSE, NOTICE, SECURITY, CONTRIBUTING, CODE_OF_CONDUCT, AGENTS.md, issue templates.
