# Changelog

All notable changes to this project are documented here. Format based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow [Semantic Versioning](https://semver.org/).

## [1.2.0] – 2026-12-23

### Changed
- Repository is fully self-contained: the lab guide, README and docs reference only files in this repository (no external lab site, no starter-kit folder needed).
- Removed lab-environment specifics (lab IP addresses, host names, access steps and default credentials). Settings templates now hold `<...>` placeholders that you replace with your own FMC address and API credentials.
- Placeholders that are left unchanged are detected and reported with a clear message before anything contacts FMC.
- Certificate verification is on in every example; turn it off only for a lab FMC with a self-signed certificate.

## [1.1.0] – 2026-12-23

### Changed
- Minimum Terraform version raised to 1.6, as in the original lab starter kit.
- Added rollback notes and how to check provider resource support.

### Added
- `docs/REFERENCES.md`.

### Removed
- The uploaded starter-kit folder. Its Terraform part was an earlier placeholder (commented-out resource); the lab objects here supersede it. The Python and Ansible parts live in their own repos.

## [1.0.0] – 2026-12-23

### Added
- Terraform configuration for FMC objects with `CiscoDevNet/fmc` v2: host, network, port, network group, and `for_each` web servers.
- Input validation (`https://` URL, `name_prefix` format, IPv4 web servers); sensitive password; `fmc_insecure` off by default.
- Lab guide (`docs/lab-guide.md`), Part 2 of the series.
- CI: `terraform fmt`, `validate`, TFLint, state/tfvars commit check.
- Compliance files: LICENSE, NOTICE, SECURITY, CONTRIBUTING, CODE_OF_CONDUCT, AGENTS.md, issue templates.
