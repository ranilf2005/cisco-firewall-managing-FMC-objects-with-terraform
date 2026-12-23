# SPDX-FileCopyrightText: 2026 Cisco Systems, Inc. and its affiliates
# SPDX-License-Identifier: Apache-2.0

output "web01_id" {
  description = "FMC ID of the WEB01 host object"
  value       = fmc_host.web01.id
}

output "app_subnet_id" {
  description = "FMC ID of the application subnet"
  value       = fmc_network.app_subnet.id
}

output "http_port_id" {
  description = "FMC ID of the HTTP port object"
  value       = fmc_port.http.id
}

output "web_servers_group" {
  description = "Name and FMC ID of the web servers network group"
  value = {
    name = fmc_network_group.web_servers.name
    id   = fmc_network_group.web_servers.id
  }
}

output "extra_web_servers" {
  description = "Extra web servers created with for_each (name => FMC ID)"
  value       = { for k, host in fmc_host.web_servers : host.name => host.id }
}
