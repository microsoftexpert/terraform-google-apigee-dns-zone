# SCOPE.md — terraform-google-apigee-dns-zone

## Design intent

A standalone module managing an org-scoped private DNS zone peered into a consumer VPC network
(`google_apigee_dns_zone.this`), used for Private Service Connect DNS resolution against the
Apigee organization.

## In scope

- `google_apigee_dns_zone.this` (keystone, standalone per organization/dns-zone-id pair).

## Out of scope / consumed by id

- `terraform-google-apigee-organization` — required, referenced via `org_id` using the parent's own
  `.id` output (CONFIRMED via a live doc example).
- The consumer VPC network — referenced via `peering_config.target_network_id` using its own
  `.id` output (CONFIRMED via the same live example), not created by this module.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `org_id` | `string` | `terraform-google-apigee-organization` (required, CONFIRMED `.id`) |
| `peering_config.target_network_id` | `string` | An externally managed `google_compute_network` (required, CONFIRMED `.id`) |

## 🔑 Required IAM Roles

- `roles/apigee.admin` or a narrower networking administration role.

## ☁️ GCP Prerequisites

- `apigee.googleapis.com` enabled.
- An Apigee organization must already exist.
- The target consumer VPC network must already exist.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Terraform-internal id | None in this batch |
| `name` | Computed resource name | None in this batch |

No `self_link`.

## Provider gotchas

- **`org_id` -> `.id`, CONFIRMED via a live doc example** — the doc example populates
  `org_id = google_apigee_organization.apigee_org.id`.
- **`peering_config.target_network_id` -> `.id`, CONFIRMED via the same live example, DESPITE the
  schema's own description reading "The name of the producer VPC network"** — the example
  populates `target_network_id = google_compute_network.apigee_network.id`. This is a confirmed
  description/example mismatch; the live example is the source of truth.
- **`description` is REQUIRED**, unlike most other Apigee resources in this batch where it is
  optional — confirmed via the live schema.
- **No `update` timeout** — confirmed only `create`/`delete`.
- **No `labels`, no `self_link`** — confirmed absent.

## Design decisions

- No natural child collection — a DNS zone is a single peering configuration, not a container for
  further child resources.
