#################################################################
# Cisco AI Defense Hybrid Connector - GCP/GKE Network
#
# Creates a VPC with 3 public subnets and 3 private subnets.
# Cloud NAT is enabled for private subnet egress. The fourth
# subnet (index 3, first private) hosts the GKE cluster and
# carries GKE secondary ranges for pods and services.
#################################################################

module "vpc_1" {
  source = "../../terraform-modules/gcp-modules/vpc"

  project    = var.gcp_project
  region     = var.gcp_region
  create_vpc = !var.use_existing_network
  vpc_name   = var.use_existing_network ? var.existing_network_name : "${var.name_prefix}-vpc-1"

  vpc_cidrs      = [var.vpc_cidr]
  create_subnets = true
  subnet_netmask = var.subnet_netmask
  subnet_names = [
    "${var.name_prefix}-vpc-1-pub-sub-1",
    "${var.name_prefix}-vpc-1-pub-sub-2",
    "${var.name_prefix}-vpc-1-pub-sub-3",
    "${var.name_prefix}-vpc-1-priv-sub-1",
    "${var.name_prefix}-vpc-1-priv-sub-2",
    "${var.name_prefix}-vpc-1-priv-sub-3",
  ]
  subnet_is_private = [false, false, false, true, true, true]

  create_cloud_nat = !var.use_existing_network

  # GKE secondary ranges are attached to the first private subnet (index 3)
  gke_subnet_index              = 3
  pods_secondary_range_name     = var.gke_pods_secondary_range_name
  pods_secondary_cidr           = "10.201.0.0/16"
  services_secondary_range_name = var.gke_services_secondary_range_name
  services_secondary_cidr       = "10.202.0.0/16"

  labels = var.tags
}
