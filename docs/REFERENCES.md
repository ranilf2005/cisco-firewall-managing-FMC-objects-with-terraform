# References

- [CiscoDevNet/fmc Terraform provider](https://registry.terraform.io/providers/CiscoDevNet/fmc/latest/docs) — communicates with FMC through the REST API; resource support depends on the provider and FMC version. Source: [CiscoDevNet/terraform-provider-fmc](https://github.com/CiscoDevNet/terraform-provider-fmc).
- [Cisco Secure Firewall Management Center REST API Quick Start Guide](https://www.cisco.com/c/en/us/support/security/defense-center/products-programming-reference-guides-list.html)
- FMC API Explorer on your FMC: `https://<fmc>/api/api-explorer`
- [Published dCloud lab guide — Part 2 (Terraform)](https://ranilf2005.github.io/dcloud_automation/lab2-terraform/)
- Companion repos: [Python (Part 1)](https://github.com/ranilf2005/cisco-firewall-automation-with-python) · [Ansible (Part 3)](https://github.com/ranilf2005/cisco-firewall-ansible-automation-with-FMC)

Before relying on a resource, confirm it exists in your installed provider:

```bash
terraform providers schema -json | jq '.provider_schemas[].resource_schemas | keys'
```
