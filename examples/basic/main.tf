terraform {
 required_version = ">= 1.12.0"
 required_providers {
 google = {
 source = "hashicorp/google"
 version = "~> 7.0"
 }
 }
}

provider "google" {}

module "apigee_org" {
 source = "git::https://github.com/microsoftexpert/terraform-google-apigee-organization.git?ref=v1.0.0"

 project_id = "casey-prod-apigee"
 analytics_region = "us-central1"
 disable_vpc_peering = true
}

resource "google_compute_network" "apigee_network" {
 name = "apigee-network"
}

module "apigee_dns_zone" {
 source = "git::https://github.com/microsoftexpert/terraform-google-apigee-dns-zone.git?ref=v1.0.0"

 org_id = module.apigee_org.id
 dns_zone_id = "internal-zone"
 domain = "internal.casey-prod-apigee.example.com"
 description = "Private zone for internal Apigee domain resolution"

 peering_config = {
 target_network_id = google_compute_network.apigee_network.id
 target_project_id = "casey-prod-apigee"
 }
}

output "dns_zone_id" {
 value = module.apigee_dns_zone.id
}
