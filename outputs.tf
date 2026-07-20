# No `self_link` output and no labels-related output: confirmed absent from this resource.

output "id" {
 description = "Terraform-internal id of the DNS zone."
 value = google_apigee_dns_zone.this.id
}

output "name" {
 description = "Computed resource name, format organizations/{{org_name}}/dnsZones/{{dns_zone_id}}."
 value = google_apigee_dns_zone.this.name
}
