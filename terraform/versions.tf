# SPDX-FileCopyrightText: 2026 Cisco Systems, Inc. and its affiliates
# SPDX-License-Identifier: Apache-2.0

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    fmc = {
      source  = "CiscoDevNet/fmc"
      version = ">= 2.8.0, < 3.0.0"
    }
  }
}
