#################################################################
# Cisco AI Defense Hybrid Connector - AWS/EKS Deployment
#################################################################

locals {
  custom_cert_public  = var.use_custom_certificate ? file("${path.root}/../../../../common/prerequisites/certificate/ai-def-cert-public.crt") : ""
  custom_cert_private = var.use_custom_certificate ? file("${path.root}/../../../../common/prerequisites/certificate/ai-def-cert-private.key") : ""
}

module "aws" {
  source = "../../module"

  name_prefix        = var.name_prefix
  vpc_cidr           = var.vpc_cidr
  subnet_netmask     = var.subnet_netmask
  gpu_node_pool_name = var.gpu_node_pool_name
  gpu_node_count     = var.gpu_node_count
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

  # GPU model and AWS-specific
  gpu_model                   = var.gpu_model
  aws_region                  = var.aws_region
  eks_gpu_instance_type       = var.eks_gpu_instance_type
  eks_cluster_version         = var.eks_cluster_version
  eks_master_authorized_cidrs = var.eks_master_authorized_cidrs
}
