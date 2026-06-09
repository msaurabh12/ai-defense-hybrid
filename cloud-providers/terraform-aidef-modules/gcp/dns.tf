#################################################################
# Cisco AI Defense Hybrid Connector - GCP/GKE DNS
#
# Creates or references a Cloud DNS managed zone and adds an
# A-record for the AI Defense ingress endpoint.
#################################################################

# Create new private DNS managed zone (when NOT using existing)
resource "google_dns_managed_zone" "main" {
  count = var.use_existing_dns_zone ? 0 : 1

  name        = var.dns_managed_zone_resource_name
  dns_name    = "${var.dns_zone_name}."
  project     = var.gcp_project
  description = "Private DNS zone for Cisco AI Defense Hybrid Connector"
  visibility  = "private"

  private_visibility_config {
    networks {
      network_url = module.vpc_1.vpc.self_link
    }
  }
}

locals {
  managed_zone_name = var.use_existing_dns_zone ? var.dns_managed_zone_resource_name : google_dns_managed_zone.main[0].name
}

# A-record: <dns_record_name>.<dns_zone_name> -> <ingress_ip>
resource "google_dns_record_set" "ai_def_ingress" {
  name         = "${var.dns_record_name}.${var.dns_zone_name}."
  project      = var.gcp_project
  managed_zone = local.managed_zone_name
  type         = "A"
  ttl          = var.dns_record_ttl
  rrdatas      = [var.ingress_ip]
}
