#################################################################
# Cisco AI Defense Hybrid Connector - All Providers
#
# Deploys AI Defense simultaneously to:
#   - AWS   (EKS in var.aws_region)
#   - Azure (AKS in var.azure_region)
#   - GCP   (GKE in var.gcp_region)
#
# All three clusters are independent. Scripts are generated into
# separate subdirectories: scripts/aws/, scripts/azure/, scripts/gcp/
# Run each provider's combined install script independently.
#################################################################

locals {
  custom_cert_public  = var.use_custom_certificate ? file("${path.root}/../../common/prerequisites/certificate/ai-def-cert-public.crt") : ""
  custom_cert_private = var.use_custom_certificate ? file("${path.root}/../../common/prerequisites/certificate/ai-def-cert-private.key") : ""
}

#################################################################
# AWS / EKS Deployment
#################################################################

module "aws" {
  source = "../../aws/ai-defense-connector/module"

  name_prefix        = var.name_prefix
  vpc_cidr           = var.aws_vpc_cidr
  subnet_netmask     = var.subnet_netmask
  gpu_node_pool_name = var.gpu_node_pool_name
  gpu_node_count     = var.gpu_node_count
  ingress_ip         = var.aws_ingress_ip
  dns_zone_name      = var.dns_zone_name
  dns_record_name    = var.aws_dns_record_name
  dns_record_ttl     = var.dns_record_ttl
  tags               = var.tags

  use_existing_network   = var.aws_use_existing_network
  existing_network_name  = var.aws_existing_network_name
  use_existing_dns_zone  = var.aws_use_existing_dns_zone
  use_custom_certificate = var.use_custom_certificate
  custom_cert_public     = local.custom_cert_public
  custom_cert_private    = local.custom_cert_private

  aidef_api_key = var.aidef_api_key

  gpu_model                   = var.aws_gpu_model
  aws_region                  = var.aws_region
  eks_gpu_instance_type       = var.eks_gpu_instance_type
  eks_cluster_version         = var.eks_cluster_version
  eks_master_authorized_cidrs = var.eks_master_authorized_cidrs
}

#################################################################
# Azure / AKS Deployment
#################################################################

module "azure" {
  source = "../../azure/ai-defense-connector/module"

  name_prefix        = var.name_prefix
  vpc_cidr           = var.azure_vpc_cidr
  subnet_netmask     = var.subnet_netmask
  gpu_node_pool_name = var.gpu_node_pool_name
  gpu_node_count     = var.gpu_node_count
  admin_username     = var.admin_username
  ingress_ip         = var.azure_ingress_ip
  dns_zone_name      = var.dns_zone_name
  dns_record_name    = var.azure_dns_record_name
  dns_record_ttl     = var.dns_record_ttl
  tags               = var.tags

  use_existing_resource_group      = var.azure_use_existing_resource_group
  use_existing_network             = var.azure_use_existing_network
  existing_network_name            = var.azure_existing_network_name
  use_existing_dns_zone            = var.azure_use_existing_dns_zone
  existing_dns_zone_resource_group = var.azure_existing_dns_zone_resource_group
  use_custom_certificate           = var.use_custom_certificate
  custom_cert_public               = local.custom_cert_public
  custom_cert_private              = local.custom_cert_private

  aidef_api_key = var.aidef_api_key

  gpu_model                        = var.gpu_model
  azure_region                     = var.azure_region
  azure_subscription_id            = var.azure_subscription_id
  azure_resource_group_name        = var.azure_resource_group_name
  azure_ssh_key_name               = var.azure_ssh_key_name
  azure_user_managed_identity_name = var.azure_user_managed_identity_name
  aks_gpu_vm_type                  = var.aks_gpu_vm_type
  aks_master_authorized_cidrs      = var.aks_master_authorized_cidrs
}

#################################################################
# GCP / GKE Deployment
#################################################################

module "gcp" {
  source = "../../gcp/ai-defense-connector/module"

  name_prefix        = var.name_prefix
  vpc_cidr           = var.gcp_vpc_cidr
  subnet_netmask     = var.subnet_netmask
  gpu_node_pool_name = var.gpu_node_pool_name
  gpu_node_count     = var.gpu_node_count
  admin_username     = var.admin_username
  ingress_ip         = var.gcp_ingress_ip
  dns_zone_name      = var.dns_zone_name
  dns_record_name    = var.gcp_dns_record_name
  dns_record_ttl     = var.dns_record_ttl
  tags               = var.tags

  use_existing_network   = var.gcp_use_existing_network
  existing_network_name  = var.gcp_existing_network_name
  use_existing_dns_zone  = var.gcp_use_existing_dns_zone
  use_custom_certificate = var.use_custom_certificate
  custom_cert_public     = local.custom_cert_public
  custom_cert_private    = local.custom_cert_private

  aidef_api_key = var.aidef_api_key

  gpu_model                         = var.gpu_model
  gcp_project                       = var.gcp_project
  gcp_region                        = var.gcp_region
  gcp_zones                         = var.gcp_zones
  gcp_ssh_public_key_file           = var.gcp_ssh_public_key_file
  gcp_gke_node_version              = var.gcp_gke_node_version
  gke_gpu_machine_type              = var.gke_gpu_machine_type
  gke_master_authorized_cidrs       = var.gke_master_authorized_cidrs
  gke_pods_secondary_range_name     = var.gke_pods_secondary_range_name
  gke_services_secondary_range_name = var.gke_services_secondary_range_name
  dns_managed_zone_resource_name    = var.gcp_dns_managed_zone_name
}
