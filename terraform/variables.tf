# SPDX-FileCopyrightText: 2026 Cisco Systems, Inc. and its affiliates
# SPDX-License-Identifier: Apache-2.0

variable "fmc_url" {
  description = "FMC base URL, for example https://198.18.1.10"
  type        = string

  validation {
    condition     = startswith(var.fmc_url, "https://")
    error_message = "fmc_url must start with https://."
  }
}

variable "fmc_username" {
  description = "FMC API username (use a dedicated API user)"
  type        = string
}

variable "fmc_password" {
  description = "FMC API password"
  type        = string
  sensitive   = true
}

variable "fmc_insecure" {
  description = "Skip TLS certificate verification. Set true ONLY for a lab FMC with a self-signed certificate."
  type        = bool
  default     = false
}

variable "name_prefix" {
  description = "Prefix for every object name, e.g. TF_LAB or your initials (TF_JD), so objects never clash"
  type        = string
  default     = "TF_LAB"

  validation {
    condition     = can(regex("^[A-Za-z][A-Za-z0-9_]{1,30}$", var.name_prefix))
    error_message = "name_prefix must start with a letter and use only letters, digits and _ (2-31 characters)."
  }
}

variable "web_servers" {
  description = "Extra web servers to create: map of NAME => IPv4 address (Task 5, for_each)"
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for ip in values(var.web_servers) : can(cidrhost("${ip}/32", 0))])
    error_message = "Every web_servers value must be a single IPv4 address, e.g. 10.50.10.12."
  }
}
