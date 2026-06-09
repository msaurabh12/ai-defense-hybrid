resource "google_compute_subnetwork" "subnets_new" {
  name                     = var.subnet_name
  project                  = var.project
  region                   = var.region
  network                  = var.vpc_self_link
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true

  dynamic "secondary_ip_range" {
    for_each = var.secondary_ip_ranges
    content {
      range_name    = secondary_ip_range.value.range_name
      ip_cidr_range = secondary_ip_range.value.ip_cidr_range
    }
  }
}
