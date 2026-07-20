# variables.tf — terraform-google-apigee-dns-zone
#
# Standalone module: `google_apigee_dns_zone.this`. An org-scoped private DNS zone peered into a
# consumer VPC network, used for Private Service Connect DNS resolution against the Apigee
# organization.
#
# CONFIRMED via a live executable doc example: `org_id` is populated from
# `google_apigee_organization.apigee_org.id` — consumes the organization's `.id` output. This
# resource's own `org_id` description explicitly states the `organizations/{{org_name}}` format.
#
# CONFIRMED via the same live example: `peering_config.target_network_id` is populated from
# `google_compute_network.apigee_network.id` — consumes the network's `.id` output, DESPITE its
# own schema description reading "The name of the producer VPC network." (a confirmed
# description/example mismatch — the live example is the source of truth, per this session's
# established discipline of trusting live examples over generic descriptions).
#
# NO `labels` VARIABLE — confirmed absent from this resource's own live schema. NO `update`
# timeout — confirmed only `create`/`delete` in the live schema.

variable "org_id" {
 description = <<-EOT
 Apigee organization this DNS zone belongs to, in the format `organizations/{{org_name}}`
 (`google_apigee_dns_zone.this.org_id`). Required.

 CONFIRMED via a live doc example to consume the organization's `.id` output. Sourceable from
 `terraform-google-apigee-organization`'s own `id` output.
 EOT
 type = string

 validation {
 condition = can(regex("^organizations/[^/]+$", var.org_id))
 error_message = "org_id: must be in the format organizations/{org_name}."
 }
}

variable "dns_zone_id" {
 description = <<-EOT
 ID of the DNS zone (`google_apigee_dns_zone.this.dns_zone_id`). Required. This is a
 force-new field.
 EOT
 type = string
}

variable "domain" {
 description = <<-EOT
 Domain for the zone (`google_apigee_dns_zone.this.domain`). Required.
 EOT
 type = string
}

variable "description" {
 description = <<-EOT
 Description for the zone (`google_apigee_dns_zone.this.description`). Required — unlike most
 other Apigee resources in this batch, the provider schema marks this field required, not
 optional.
 EOT
 type = string
}

variable "peering_config" {
 description = <<-EOT
 Peering zone configuration (`google_apigee_dns_zone.this.peering_config`). Required, single
 nested block.

 `target_network_id` (required string) — CONFIRMED via a live doc example to consume the
 producer VPC network's `.id` output, DESPITE the schema's own description reading "The name
 of the producer VPC network" — the live example is the source of truth here, not the
 description text. Sourceable from a `google_compute_network` resource's own `id` output.
 `target_project_id` (required string) — the GCP project ID containing the producer VPC
 network (a plain project ID string, e.g. from `data.google_client_config.current.project`,
 NOT a `google_apigee_organization`-style `organizations/{{org}}` path).
 EOT
 type = object({
 target_network_id = string
 target_project_id = string
 })
}

variable "deletion_policy" {
 description = <<-EOT
 Whether Terraform is prevented from destroying this DNS zone
 (`google_apigee_dns_zone.this.deletion_policy`). One of `"DELETE"`, `"ABANDON"`, or
 `"PREVENT"`.

 Defaults to `"PREVENT"` — a house extension over the provider's own native `"DELETE"` default.
 EOT
 type = string
 default = "PREVENT"

 validation {
 condition = contains(["DELETE", "ABANDON", "PREVENT"], var.deletion_policy)
 error_message = "deletion_policy: must be one of \"DELETE\", \"ABANDON\", or \"PREVENT\"."
 }
}

variable "timeouts" {
 description = <<-EOT
 Optional create/delete timeouts for `google_apigee_dns_zone.this`. NOTE: no `update`
 timeout — confirmed absent from this resource's own schema.
 EOT
 type = object({
 create = optional(string)
 delete = optional(string)
 })
 default = null
}
