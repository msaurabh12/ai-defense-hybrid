################################################################################################################################
# Create VPC Network
################################################################################################################################

## VPC Network

resource "google_compute_network" "vpc_new" {
  count                   = var.create_vpc == true ? 1 : 0
  name                    = var.vpc_name
  project                 = var.project
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}

## Subnets

module "subnets_new" {
  count         = var.create_subnets == true ? length(var.subnet_names) : 0
  source        = "./subnets"
  project       = var.project
  region        = var.region
  vpc_self_link = local.vpc.self_link
  subnet_name   = var.subnet_names[count.index]
  subnet_cidr   = local.subnet_cidrs[count.index]
  is_private    = var.subnet_is_private[count.index]
  secondary_ip_ranges = var.gke_subnet_index == count.index ? [
    {
      range_name    = var.pods_secondary_range_name
      ip_cidr_range = var.pods_secondary_cidr
    },
    {
      range_name    = var.services_secondary_range_name
      ip_cidr_range = var.services_secondary_cidr
    }
  ] : []
  labels        = var.labels
  module_labels = var.module_labels
}

################################################################################################################################
# Cloud Router + Cloud NAT (replaces Azure NAT Gateway)
################################################################################################################################

resource "google_compute_router" "vpc_router" {
  count   = var.create_cloud_nat == true ? 1 : 0
  name    = "${var.vpc_name}-router"
  project = var.project
  region  = var.region
  network = local.vpc.self_link
}

resource "google_compute_router_nat" "vpc_nat" {
  count                              = var.create_cloud_nat == true ? 1 : 0
  name                               = "${var.vpc_name}-nat"
  project                            = var.project
  region                             = var.region
  router                             = google_compute_router.vpc_router[0].name
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  dynamic "subnetwork" {
    for_each = [for i, name in var.subnet_names : i if var.subnet_is_private[i]]
    content {
      name                    = module.subnets_new[subnetwork.value].subnet.id
      source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
    }
  }

  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

################################################################################################################################
# Data source for existing VPC
################################################################################################################################

data "google_compute_network" "vpc_existing" {
  count   = var.create_vpc == true ? 0 : 1
  name    = var.vpc_name
  project = var.project
}
