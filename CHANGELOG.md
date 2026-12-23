# Changelog

All notable changes to this project are documented here. Format based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow [Semantic Versioning](https://semver.org/).

## [1.0.0] – 2026-12-23

### Added
- Terraform configuration for FMC objects with `CiscoDevNet/fmc` v2: host, network, port, network group, and `for_each` web servers.
- Input validation (`https://` URL, `name_prefix` format, IPv4 web servers); sensitive password; `fmc_insecure` off by default.
- Lab guide (`docs/lab-guide.md`) for the dCloud Secure Firewall Automation lab, Part 2.
- CI: `terraform fmt`, `validate`, TFLint, state/tfvars commit check.
- Compliance files: LICENSE, NOTICE, SECURITY, CONTRIBUTING, CODE_OF_CONDUCT, AGENTS.md, issue templates.
