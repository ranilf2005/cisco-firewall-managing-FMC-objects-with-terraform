# Lab Guide — Managing FMC Objects with Terraform

Part 2 of a three-part series. Everything you need is in this repository: the configuration in [`terraform/`](../terraform) and the variables template [`terraform/terraform.tfvars.example`](../terraform/terraform.tfvars.example).

**Time:** about 45 minutes · **Level:** beginner, no previous Terraform experience needed

In Part 1 you wrote step-by-step scripts (*how* to create each object). Here you **describe the end result** (*what* should exist) and Terraform works out the steps. You will build the objects for a simple web application, **update** one, **detect and fix drift**, **scale out** with a loop, and **clean everything up**.

> **Use a lab FMC.** You provide your own FMC address and credentials — nothing is pre-filled.

| Part | Tool | Style |
|------|------|-------|
| [Part 1 — Python](https://github.com/ranilf2005/cisco-firewall-automation-with-python) | Python + REST API | *Imperative*: you code every API call |
| **Part 2 — this repo** | Terraform | *Declarative*: you describe the desired state |
| [Part 3 — Ansible](https://github.com/ranilf2005/cisco-firewall-ansible-automation-with-FMC) | Ansible | *Task-based*: playbooks call FMC operations |

---

## Overview

Terraform is an *Infrastructure as Code* tool. You describe objects in `*.tf` files; Terraform **compares** that with what exists on FMC and **creates, updates or deletes** objects until they match. It talks to FMC through the **`CiscoDevNet/fmc` provider** (REST API) and records what it manages in a **state file** (`terraform.tfstate`).

### What you will build

| FMC object | Type | Value | Terraform resource |
|------------|------|-------|--------------------|
| `<PREFIX>_WEB01` | Host | `10.50.10.11` | `fmc_host.web01` |
| `<PREFIX>_APP_SUBNET` | Network | `10.50.10.0/24` | `fmc_network.app_subnet` |
| `<PREFIX>_HTTP` | Port | `TCP/80` | `fmc_port.http` |
| `<PREFIX>_WEB_SERVERS` | Network group | all web server hosts | `fmc_network_group.web_servers` |

`<PREFIX>` is `name_prefix` from `terraform.tfvars`, for example `TF_LAB` → `TF_LAB_WEB01`.

### Learning objectives

- The workflow **`init` → `validate` → `plan` → `apply` → `destroy`**
- Reading a plan: **`+` create**, **`~` update**, **`-` delete**, **`-/+` replace**
- How Terraform **orders** creation from dependencies
- How Terraform **detects and corrects drift**
- Creating many objects from one block with **`for_each`**

---

## Before you start

| Item | Notes |
|------|-------|
| A lab **FMC** (7.x) | Any lab: Cisco Modeling Labs, a virtual lab, or a test appliance |
| An FMC **API user** | A dedicated account allowed to create and delete objects |
| **Terraform** 1.6+ | <https://developer.hashicorp.com/terraform/install> |
| HTTPS access | From your workstation to FMC, and to the Terraform Registry for `terraform init` |

Have these values ready — **they are not in this repository**: your FMC address (`https://<your-fmc-address>`), API username and password.

> **Do I need to deploy?** No. These objects are not used by any access rule, so they do not change traffic on the FTD.

### Project files

```text
terraform/
├── .terraform/                # provider plugins downloaded by "terraform init"
├── .terraform.lock.hcl        # pins the exact provider version (commit it)
├── .tflint.hcl                # linter settings
├── versions.tf                # required Terraform and provider versions
├── provider.tf                # how to connect to FMC
├── variables.tf               # input declarations with validation
├── main.tf                    # THE OBJECTS YOU WANT
├── outputs.tf                 # object IDs printed after apply
├── terraform.tfvars.example   # template for your values
├── terraform.tfvars           # your values (Step 1, git-ignored)
└── terraform.tfstate          # created by apply (git-ignored; do not edit)
```

---

## Step 1 — Prepare your variables

```bash
git clone https://github.com/ranilf2005/cisco-firewall-managing-FMC-objects-with-terraform.git
cd cisco-firewall-managing-FMC-objects-with-terraform/terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and **replace every `<...>` placeholder** with your own values:

| Variable | Set it to |
|----------|-----------|
| `fmc_url` | `https://<your-fmc-address>` |
| `fmc_username` / `fmc_password` | Your FMC API user |
| `fmc_insecure` | `false`; set `true` only if your **lab** FMC uses a self-signed certificate |
| `name_prefix` | Something unique, for example your initials (`TF_JD`) |

> If a placeholder is left in place, `terraform plan` stops with a message telling you which variable to set.
>
> Prefer not to write the password to a file? Remove that line and `export TF_VAR_fmc_password='...'`.

**Why a `name_prefix`?** FMC object names must be unique. A personal prefix keeps every student's objects separate on a shared FMC — the **same code** produces **isolated** environments by changing one variable.

---

## Step 2 — Initialize and validate

```bash
terraform init       # downloads the CiscoDevNet/fmc provider into .terraform/
terraform validate   # checks syntax and attribute names, no FMC contact
```

Expected: `Terraform has been successfully initialized!` and `Success! The configuration is valid.`

> Red squiggles in your editor ("Unexpected attribute", "No declaration found") are editor hints only. If `terraform validate` succeeds, the configuration is correct.

---

## Step 3 — Preview the changes

```bash
terraform plan
```

`plan` logs in to FMC, compares your code with what exists, and shows what *would* change. Expected: **`Plan: 4 to add, 0 to change, 0 to destroy.`** Nothing is created yet.

---

## Step 4 — Create the objects

```bash
terraform apply      # review the plan, type yes
```

Expected: **`Apply complete! Resources: 4 added`**, then the outputs (`web01_id`, `app_subnet_id`, `http_port_id`, `web_servers_group`).

**Dependencies:** `web01`, `http` and `app_subnet` are created in parallel. `fmc_network_group.web_servers` waits for `fmc_host.web01`, because the group references the host's ID. Terraform builds this ordering automatically.

Check in FMC: **Objects ▸ Object Management ▸ Network** and **Port**. The list is paged — type your prefix in **Filter**.

---

## Step 5 — Update an object

In `main.tf`, change the HTTP port from `"80"` to `"8080"`:

```hcl
resource "fmc_port" "http" {
  name        = "${var.name_prefix}_HTTP"
  protocol    = "TCP"
  port        = "8080"
  description = "HTTP - managed by Terraform"
}
```

```bash
terraform apply
```

Expected: **`1 to change`** (`~`). The object is updated **in place**; its ID stays the same.

**Put it back:** change the port to `"80"` and run `terraform apply` again.

---

## Step 6 — Detect drift

1. In the FMC GUI open `<PREFIX>_WEB01`, change its **description**, and **Save**.
2. Run `terraform plan`. It shows `~ description = "<your edit>" -> "Web server 01 - managed by Terraform"`.
3. Run `terraform apply` to restore the value in the code.

With Infrastructure as Code, **the code is the source of truth**. Every `plan` doubles as an audit of manual changes; many teams run it on a schedule.

---

## Step 7 — Add more servers with `for_each`

In `terraform.tfvars`, uncomment:

```hcl
web_servers = {
  WEB02 = "10.50.10.12"
  WEB03 = "10.50.10.13"
}
```

```bash
terraform apply
```

Expected: **`2 to add, 1 to change`** — two new hosts, and the group updated to include them. (If you skipped the apply in Step 6, you will see 2 to change, because the drift is fixed in the same run.)

Try it: add `WEB04 = "10.50.10.14"` and apply again. One line of data, one more object, no new code.

---

## Step 8 — Clean up

```bash
terraform destroy    # type yes
```

Every object from this lab (4 original + extra servers) is removed. Terraform deletes **only** what is in its state, so objects from Part 1 are untouched.

---

## Summary

| You learned | Command / concept |
|-------------|-------------------|
| Prepare a working folder | `terraform init` |
| Catch mistakes early | `terraform validate` |
| Preview before changing | `terraform plan` (`+`, `~`, `-`) |
| Make reality match the code | `terraform apply` |
| Automatic ordering | dependency graph (group after its hosts) |
| Detect manual changes | drift shown by `plan` |
| Scale with data, not code | `for_each` over a map |
| Clean, complete removal | `terraform destroy` |

**Next:** automate FMC with playbooks in [Part 3 — Ansible](https://github.com/ranilf2005/cisco-firewall-ansible-automation-with-FMC).

---

## Check what your provider supports

Resource names and attributes depend on the provider version. The original starter kit shipped only a placeholder `main.tf` for this reason. This repo uses the `CiscoDevNet/fmc` v2 resources (`fmc_host`, `fmc_network`, `fmc_port`, `fmc_network_group`); to confirm them for your installed provider:

```bash
terraform providers schema -json | jq '.provider_schemas[].resource_schemas | keys'
```

---

## Useful extra commands

| Command | What it does |
|---------|--------------|
| `terraform state list` | Lists every resource Terraform manages |
| `terraform state show fmc_host.web01` | Shows the stored attributes of one resource |
| `terraform output` | Prints the outputs again |
| `terraform fmt` | Formats `.tf` files |
| `terraform plan -out=tfplan` then `terraform apply tfplan` | Applies **exactly** the plan you reviewed |

---

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|--------------|-----|
| `authentication failed, status code: 401` | Wrong URL, username or password | Fix `terraform.tfvars` |
| `Set fmc_... (replace the <...> placeholder)` | A placeholder was left in `terraform.tfvars` | Replace it with your value |
| `fmc_url must be your FMC address starting with https://` | URL typo or placeholder left in place | Use `https://<your-fmc-address>` |
| x509 / certificate error | Lab FMC uses a self-signed certificate | `fmc_insecure = true` (lab only) |
| `Failed to query available provider packages` | No internet access to the registry | Allow HTTPS to registry.terraform.io, or use a provider mirror |
| Duplicate name / object already exists | Another object uses that name | Change `name_prefix` |
| `Error: No configuration files` | Wrong folder | `cd terraform` |
| Objects not visible in FMC | Paged list | Use **Filter** with your prefix |
| Plan shows unexpected changes | Drift (someone edited in the GUI) | Review, then `terraform apply` |
