# ☁️ Google Cloud **Apigee DNS Zone** Terraform Module

> Manages an org-scoped private DNS zone peered into a consumer VPC network for Private Service
> Connect DNS resolution. Targets `hashicorp/google ~> 7.0`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC?logo=terraform)
![Provider](https://img.shields.io/badge/google-~%3E7.0-4285F4?logo=googlecloud)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Module Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resource Count](https://img.shields.io/badge/resources-1-2E7D32)
![Posture](https://img.shields.io/badge/posture-plan--only-174EA6)

---

## 🧩 Overview

- Provisions a single `google_apigee_dns_zone` — a private DNS zone peered into a consumer VPC
 network for resolving Apigee-managed domains via Private Service Connect.
- `peering_config` is required with exactly one nested block naming the target network and
 project.
- `description` is a REQUIRED field on this resource — unlike most other Apigee resources in this
 batch, where it is optional.

> ⚠️ **Confirmed description/example mismatch:** `peering_config.target_network_id`'s own schema
> description reads "The name of the producer VPC network," but the live doc example populates it
> with the network's `.id` output, not its `.name`. This module follows the confirmed example.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
flowchart LR
 ORG["terraform-google-apigee-organization<br/>(required)"]:::keystone
 NET["google_compute_network<br/>(external, consumer VPC)"]:::sibling
 THIS["terraform-google-apigee-dns-zone<br/>(this module — standalone)"]:::thismodule

 ORG -.->|"id -> org_id"| THIS
 NET -.->|"id -> peering_config.target_network_id"| THIS

 classDef thismodule fill:#4285F4,color:#FFFFFF,stroke:#174EA6,stroke-width:1px;
 classDef keystone fill:#174EA6,color:#FFFFFF,stroke:#174EA6,stroke-width:1px;
 classDef sibling fill:#E8EAED,color:#202124,stroke:#9AA0A6,stroke-width:1px;
```

---

## 🧬 What this builds

```mermaid
flowchart TB
 subgraph Inputs
 ORGID["var.org_id"]
 ZID["var.dns_zone_id"]
 DOMAIN["var.domain"]
 DESC["var.description"]
 PCFG["var.peering_config"]
 end

 KEYSTONE["google_apigee_dns_zone.this"]:::keystone

 ORGID --> KEYSTONE
 ZID --> KEYSTONE
 DOMAIN --> KEYSTONE
 DESC --> KEYSTONE
 PCFG --> KEYSTONE

 KEYSTONE --> OUTID["id, name"]

 classDef keystone fill:#174EA6,color:#FFFFFF,stroke:#174EA6,stroke-width:1px;
```

**Resource inventory**: one resource, `google_apigee_dns_zone.this`.

---

## ✅ Provider / Versions

| Item | Value |
|---|---|
| Terraform | `>= 1.12.0` |
| `google` provider | `~> 7.0` |
| Provider block | None — the caller configures `google` |

**Schema notes that bite**:

- `org_id` is CONFIRMED via a live doc example to consume the organization's `.id` output.
- `peering_config.target_network_id` is CONFIRMED via the same example to consume the network's
 `.id` output — despite its own schema description reading "The name of the producer VPC
 network."
- `description` is REQUIRED — unlike most sibling resources in this batch.
- No `update` timeout — confirmed only `create`/`delete`.
- No `labels` — confirmed absent.

---

## 🔑 Required IAM Roles

- `roles/apigee.admin` or a narrower networking administration role.

---

## ☁️ GCP Prerequisites

- `apigee.googleapis.com` enabled.
- An Apigee organization must already exist.
- The target consumer VPC network must already exist.

---

## 📁 Module Structure

```
terraform-google-apigee-dns-zone/
├── providers.tf # required_providers + required_version
├── variables.tf # org_id, dns_zone_id, domain, description, peering_config, deletion_policy, timeouts
├── main.tf # google_apigee_dns_zone.this
├── outputs.tf # id, name
├── README.md
├── SCOPE.md
└── examples/
 └── basic/
```

---

## ⚙️ Quick Start

```hcl
module "apigee_dns_zone" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-dns-zone.git?ref=v1.0.0"

  org_id      = module.apigee_org.id
  dns_zone_id = "internal-zone"
  domain      = "internal.casey-prod-apigee.example.com"
  description = "Private zone for internal Apigee domain resolution"

  peering_config = {
    target_network_id = google_compute_network.consumer_vpc.id
    target_project_id = "casey-prod-networking"
  }
}
```

> ℹ️ The caller configures the `google` provider block with valid ADC, Workload Identity
> Federation, or a service-account key per our authentication model.

---

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Source module |
|---|---|---|
| `org_id` | `string` | `terraform-google-apigee-organization` (required, CONFIRMED `.id`) |
| `peering_config.target_network_id` | `string` | An externally managed `google_compute_network` (required, CONFIRMED `.id`) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Terraform-internal id | None in this batch |
| `name` | Computed resource name | None in this batch |

No `self_link`.

---

## 📚 Example Library

<details>
<summary><strong>1 · Matches the upstream doc example</strong></summary>

```hcl
module "apigee_dns_zone" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-dns-zone.git?ref=v1.0.0"

  org_id      = module.apigee_org.id
  dns_zone_id = "test1"
  domain      = "foo.com"
  description = "test"

  peering_config = {
    target_network_id = google_compute_network.apigee_network.id
    target_project_id = "casey-prod-apigee"
  }
}
```
</details>

<details>
<summary><strong>2 · Internal domain resolution</strong></summary>

```hcl
module "apigee_dns_zone_internal" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-dns-zone.git?ref=v1.0.0"

  org_id      = module.apigee_org.id
  dns_zone_id = "internal-zone"
  domain      = "internal.casey-prod-apigee.example.com"
  description = "Private zone for internal Apigee domain resolution"

  peering_config = {
    target_network_id = google_compute_network.consumer_vpc.id
    target_project_id = "casey-prod-networking"
  }
}
```
</details>

<details>
<summary><strong>3 · Cross-project peering (network in a shared VPC host project)</strong></summary>

```hcl
module "apigee_dns_zone_shared_vpc" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-dns-zone.git?ref=v1.0.0"

  org_id      = module.apigee_org.id
  dns_zone_id = "shared-vpc-zone"
  domain      = "apigee.casey-shared-vpc.example.com"
  description = "Zone peered into the shared VPC host project"

  peering_config = {
    target_network_id = data.google_compute_network.shared_vpc.id
    target_project_id = "casey-shared-vpc-host"
  }
}
```
</details>

<details>
<summary><strong>4 · Custom deletion_policy (ABANDON for a throwaway test zone)</strong></summary>

```hcl
module "apigee_dns_zone_scratch" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-dns-zone.git?ref=v1.0.0"

  org_id          = module.apigee_org.id
  dns_zone_id     = "scratch-zone"
  domain          = "scratch.example.com"
  description     = "Throwaway test zone"
  deletion_policy = "ABANDON"

  peering_config = {
    target_network_id = google_compute_network.apigee_network.id
    target_project_id = "casey-prod-apigee"
  }
}
```
</details>

<details>
<summary><strong>5 · Custom timeouts</strong></summary>

```hcl
module "apigee_dns_zone" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-dns-zone.git?ref=v1.0.0"

  org_id      = module.apigee_org.id
  dns_zone_id = "test1"
  domain      = "foo.com"
  description = "test"

  peering_config = {
    target_network_id = google_compute_network.apigee_network.id
    target_project_id = "casey-prod-apigee"
  }

  timeouts = {
    create = "10m"
    delete = "10m"
  }
}
```
</details>

<details>
<summary><strong>6 · Multiple zones for different domains</strong></summary>

```hcl
module "apigee_dns_zone_primary" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-dns-zone.git?ref=v1.0.0"

  org_id      = module.apigee_org.id
  dns_zone_id = "primary-zone"
  domain      = "api.casey-prod-apigee.example.com"
  description = "Primary API domain zone"

  peering_config = {
    target_network_id = google_compute_network.apigee_network.id
    target_project_id = "casey-prod-apigee"
  }
}

module "apigee_dns_zone_partner" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-dns-zone.git?ref=v1.0.0"

  org_id      = module.apigee_org.id
  dns_zone_id = "partner-zone"
  domain      = "partner-api.casey-prod-apigee.example.com"
  description = "Partner-facing API domain zone"

  peering_config = {
    target_network_id = google_compute_network.apigee_network.id
    target_project_id = "casey-prod-apigee"
  }
}
```
> ℹ️ Each zone is its own singleton — one module instance per `dns_zone_id`, never a `for_each`
> inside a single instance.
</details>

<details>
<summary><strong>7 · Reading the computed resource name back</strong></summary>

```hcl
output "dns_zone_name" {
  value = module.apigee_dns_zone.name
}
```
</details>

<details>
<summary><strong>8 · 🏗️ End-to-end composition</strong></summary>

```hcl
module "apigee_org" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-organization.git?ref=v1.0.0"

  project_id          = "casey-prod-apigee"
  analytics_region    = "us-central1"
  disable_vpc_peering = true
}

resource "google_compute_network" "apigee_network" {
  name = "apigee-network"
}

module "apigee_dns_zone" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-dns-zone.git?ref=v1.0.0"

  org_id      = module.apigee_org.id
  dns_zone_id = "internal-zone"
  domain      = "internal.casey-prod-apigee.example.com"
  description = "Private zone for internal Apigee domain resolution"

  peering_config = {
    target_network_id = google_compute_network.apigee_network.id
    target_project_id = "casey-prod-apigee"
  }
}
```
</details>

---

## 📥 Inputs

| Group | Variables |
|---|---|
| Identity | `org_id`, `dns_zone_id`, `domain`, `description` |
| Peering | `peering_config` |
| Lifecycle | `deletion_policy`, `timeouts` |

<details>
<summary>Full <code>object</code> schemas</summary>

```hcl
variable "org_id" {
  type = string
}

variable "dns_zone_id" {
  type = string
}

variable "domain" {
  type = string
}

variable "description" {
  type = string
}

variable "peering_config" {
  type = object({
    target_network_id = string
    target_project_id = string
  })
}

variable "deletion_policy" {
  type    = string
  default = "PREVENT"
}

variable "timeouts" {
  type = object({
    create = optional(string)
    delete = optional(string)
  })
  default = null
}
```
</details>

---

## 🧾 Outputs

| Output | Description |
|---|---|
| `id` | Terraform-internal id of the DNS zone |
| `name` | Computed resource name |

No `self_link` output.

---

## 🧠 Architecture Notes

- `org_id` and `peering_config.target_network_id` both consume `.id` outputs — CONFIRMED via a
 live doc example, with `target_network_id`'s consumption directly contradicting its own schema
 description text.
- `description` is required, not optional — a confirmed exception in this batch.

---

## 🧱 Design Principles

| Concern | Secure default | Opt-out (explicit) |
|---|---|---|
| Zone deletion | `deletion_policy = "PREVENT"` | Caller sets `"DELETE"` or `"ABANDON"` explicitly |

---

## 🚀 Runbook

```bash
terraform init -backend=false
terraform validate
terraform fmt -check
```

Pin `?ref=v1.0.0` — never a branch. This library is plan-only; a human applies from CI with valid
credentials.

---

## 🧪 Testing

`validate`/`fmt -check` confirm structural and syntactic correctness only. They do NOT confirm the
target network exists, that the target project is correct, or that DNS resolution actually works
across the peering — those surface only at `apply` time or in subsequent DNS lookups against a
real project.

---

## 💬 Example Output

```
id = "organizations/casey-prod-apigee/dnsZones/internal-zone"
name = "organizations/casey-prod-apigee/dnsZones/internal-zone"
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| DNS resolution fails from the consumer VPC | `peering_config.target_network_id`/`target_project_id` don't match the actual consumer network | Confirm both values match the network that should resolve this zone |
| `plan` rejects missing `description` | `description` omitted | Supply a non-null description — this field is required |

---

## 🔗 Related Docs

- [`google_apigee_dns_zone` resource docs](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/apigee_dns_zone)
- `terraform-google-apigee-organization` — required parent module
- This module's [`SCOPE.md`](./SCOPE.md)
