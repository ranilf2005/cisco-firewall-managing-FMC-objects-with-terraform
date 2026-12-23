# SPDX-FileCopyrightText: 2026 Cisco Systems, Inc. and its affiliates
# SPDX-License-Identifier: Apache-2.0

# Terraform lab: build the FMC objects for a simple "web app".
# See docs/lab-guide.md for the step-by-step tasks.

# --- Task 1: individual objects ---------------------------------------------

resource "fmc_host" "web01" {
  name        = "${var.name_prefix}_WEB01"
  ip          = "10.50.10.11"
  description = "Web server 01 - managed by Terraform"
}

resource "fmc_network" "app_subnet" {
  name        = "${var.name_prefix}_APP_SUBNET"
  prefix      = "10.50.10.0/24"
  description = "Application subnet - managed by Terraform"
}

resource "fmc_port" "http" {
  name        = "${var.name_prefix}_HTTP"
  protocol    = "TCP"
  port        = "80"
  description = "HTTP - managed by Terraform"
}

# --- Task 5: many objects from one block (for_each) -------------------------

resource "fmc_host" "web_servers" {
  for_each = var.web_servers

  name        = "${var.name_prefix}_${each.key}"
  ip          = each.value
  description = "Web server ${each.key} - managed by Terraform"
}

# --- Network group: WEB01 plus every extra web server ------------------------
# Referencing the hosts' IDs makes Terraform create the group after them.

resource "fmc_network_group" "web_servers" {
  name        = "${var.name_prefix}_WEB_SERVERS"
  description = "All web servers - managed by Terraform"

  objects = concat(
    [{ id = fmc_host.web01.id }],
    [for host in fmc_host.web_servers : { id = host.id }],
  )
}
