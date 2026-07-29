#################################################################
# Cisco AI Defense Hybrid Connector - Azure/AKS Deployment
#################################################################

locals {
  custom_cert_public  = var.use_custom_certificate ? file("${path.root}/../../../../common/prerequisites/certificate/ai-def-cert-public.crt") : ""
  custom_cert_private = var.use_custom_certificate ? file("${path.root}/../../../../common/prerequisites/certificate/ai-def-cert-private.key") : ""
}

module "azure" {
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
  use_existing_resource_group      = var.use_existing_resource_group
  use_existing_network             = var.use_existing_network
  existing_network_name            = var.existing_network_name
  use_existing_dns_zone            = var.use_existing_dns_zone
  existing_dns_zone_resource_group = var.existing_dns_zone_resource_group
  use_custom_certificate           = var.use_custom_certificate
  custom_cert_public               = local.custom_cert_public
  custom_cert_private              = local.custom_cert_private

  # AI Defense API key
  aidef_api_key = var.aidef_api_key

  # GPU model and Azure-specific
  gpu_model                        = var.gpu_model
  azure_region                     = var.azure_region
  azure_subscription_id            = var.azure_subscription_id
  azure_resource_group_name        = var.azure_resource_group_name
  azure_ssh_key_name               = var.azure_ssh_key_name
  azure_user_managed_identity_name = var.azure_user_managed_identity_name
  aks_gpu_vm_type                  = var.aks_gpu_vm_type
  aks_master_authorized_cidrs      = var.aks_master_authorized_cidrs
}
