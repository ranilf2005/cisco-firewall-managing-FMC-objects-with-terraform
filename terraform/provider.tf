# SPDX-FileCopyrightText: 2026 Cisco Systems, Inc. and its affiliates
# SPDX-License-Identifier: Apache-2.0

# Connection to Firewall Management Center. Values come from variables
# (terraform.tfvars or TF_VAR_* environment variables) - never hard-code them.
provider "fmc" {
  url      = var.fmc_url
  username = var.fmc_username
  password = var.fmc_password
  insecure = var.fmc_insecure
}
