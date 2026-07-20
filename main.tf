# main.tf — terraform-google-apigee-dns-zone
#
# Standalone module: `google_apigee_dns_zone.this`. `org_id` and `peering_config.target_network_id`
# both consume `.id` outputs — CONFIRMED via a live doc example.

resource "google_apigee_dns_zone" "this" {
 org_id = var.org_id
 dns_zone_id = var.dns_zone_id
 domain = var.domain
 description = var.description

 peering_config {
 target_network_id = var.peering_config.target_network_id
 target_project_id = var.peering_config.target_project_id
 }

 deletion_policy = var.deletion_policy

 dynamic "timeouts" {
 for_each = var.timeouts != null ? [var.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 delete = try(timeouts.value.delete, null)
 }
 }
}
