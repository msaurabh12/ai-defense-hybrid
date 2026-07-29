#################################################################
# Cisco AI Defense Hybrid Connector - GCP/GKE Deployment
#################################################################

locals {
  custom_cert_public  = var.use_custom_certificate ? file("${path.root}/../../../../common/prerequisites/certificate/ai-def-cert-public.crt") : ""
  custom_cert_private = var.use_custom_certificate ? file("${path.root}/../../../../common/prerequisites/certificate/ai-def-cert-private.key") : ""
}

module "gcp" {
  source = "../../module"

  name_prefix        = var.name_prefix
  vpc_cidr           = var.vpc_cidr
  subnet_netmask     = var.subnet_netmask
  gpu_node_pool_name = var.gpu_node_pool_name
  gpu_node_count     = var.gpu_node_count
  admin_username     = var.admin_username
  ingress_ip         = var.ingress_ip
  dns_zone_name      = var.dns_zone_name
  dns_record_name    = var.dns_record_name
  dns_record_ttl     = var.dns_record_ttl
  tags               = var.tags

  # Existing infrastructure options
  use_existing_network   = var.use_existing_network
  existing_network_name  = var.existing_network_name
  use_existing_dns_zone  = var.use_existing_dns_zone
  use_custom_certificate = var.use_custom_certificate
  custom_cert_public     = local.custom_cert_public
  custom_cert_private    = local.custom_cert_private

  # AI Defense API key
  aidef_api_key = var.aidef_api_key

  # GPU model and GCP-specific
  gpu_model                         = var.gpu_model
  gcp_project                       = var.gcp_project
  gcp_region                        = var.gcp_region
  gcp_zones                         = var.gcp_zones
  gcp_gke_node_version              = var.gcp_gke_node_version
  gcp_ssh_public_key_file           = var.gcp_ssh_public_key_file
  gke_gpu_machine_type              = var.gke_gpu_machine_type
  gke_master_authorized_cidrs       = var.gke_master_authorized_cidrs
  gke_pods_secondary_range_name     = var.gke_pods_secondary_range_name
  gke_services_secondary_range_name = var.gke_services_secondary_range_name
  dns_managed_zone_resource_name    = var.gcp_dns_managed_zone_name
}
