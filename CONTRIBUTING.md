# Contributing

Thanks for helping improve this project. Bug reports, documentation fixes and new use cases are all welcome.

## Ground rules

- Follow the [Code of Conduct](./CODE_OF_CONDUCT.md).
- Never include passwords, tokens, customer data, real hostnames or production IP addresses in issues, commits or screenshots.
- Read [SECURITY.md](./SECURITY.md) before changing anything that writes to FMC.

## Rules for changes

1. Keep every value that differs between environments (URL, credentials, prefix, servers) in `variables.tf`, never hard-coded in `main.tf` or `provider.tf`.
2. Mark secrets `sensitive = true`. Never commit `terraform.tfvars`, state files or plan files.
3. Run `terraform fmt -recursive`, `terraform validate` and `tflint` before opening a pull request.
4. Show the `terraform plan` output for your change in the pull request description (from a lab FMC).
5. Commit `.terraform.lock.hcl` when you change the provider version.

## Workflow

1. Fork the repository and create a branch: `git checkout -b feature/my-change`
2. Make your change and run the checks listed in the README ("Running the checks").
3. Test against a **lab** FMC (CML, a virtual lab or a test appliance) — never production.
4. Update `CHANGELOG.md` and the docs, then open a pull request describing what you changed and how you tested it.

By contributing, you agree that your contributions are licensed under the [Apache License 2.0](./LICENSE).
