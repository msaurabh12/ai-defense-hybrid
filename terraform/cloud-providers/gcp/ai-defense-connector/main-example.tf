# #################################################################
# # Cisco AI Defense Hybrid Connector - GCP/GKE Example
# #
# # This is an example showing how to call the GCP AI Defense
# # module from the project root directory.
# #
# # To use this example:
# #   1. Uncomment all lines below (remove the leading "# ")
# #   2. Update the variable values to match your environment
# #   3. Run: terraform init && terraform plan && terraform apply
# #
# # For other providers (AWS/Azure) or multi-cloud deployments,
# # see the examples/ directory.
# #################################################################
#
# terraform {
#   required_version = ">= 1.5.0"
#
#   required_providers {
#     google = {
#       source  = "hashicorp/google"
#       version = "~> 6.0"
#     }
#     random = {
#       source  = "hashicorp/random"
#       version = "~> 3.0"
#     }
#     time = {
#       source  = "hashicorp/time"
#       version = "~> 0.9"
#     }
#     tls = {
#       source  = "hashicorp/tls"
#       version = "~> 4.0"
#     }
#   }
# }
#
# provider "google" {
#   project = "your-gcp-project-id"
#   region  = "us-central1"
# }
#
# #################################################################
# # Custom Certificate (Optional - BYOC)
# #################################################################
#
# locals {
#   use_custom_certificate = false
#   custom_cert_public     = local.use_custom_certificate ? file("${path.root}/../../common/prerequisites/certificate/ai-def-cert-public.crt") : ""
#   custom_cert_private    = local.use_custom_certificate ? file("${path.root}/../../common/prerequisites/certificate/ai-def-cert-private.key") : ""
# }
#
# #################################################################
# # GCP / GKE AI Defense Module
# #################################################################
#
# module "gcp" {
#   source = "./module"
#
#   # Common variables
#   name_prefix        = "ai-def"
#   vpc_cidr           = "10.200.0.0/16"
#   subnet_netmask     = 24
#   gpu_node_pool_name = "aidefnp1"
#   gpu_node_count     = 4
#   admin_username     = "gcpadmin"
#   ingress_ip         = "10.200.3.100"
#   dns_zone_name      = "gruveai.com"
#   dns_record_name    = "aid-rte-gke"
#   dns_record_ttl     = 60
#   tags = {
#     "project"     = "cisco-ai-defense-gke"
#     "deployed-by" = "terraform"
#   }
#
#   # Existing infrastructure options
#   use_existing_network   = false
#   existing_network_name  = ""
#   use_existing_dns_zone  = false
#   use_custom_certificate = local.use_custom_certificate
#   custom_cert_public     = local.custom_cert_public
#   custom_cert_private    = local.custom_cert_private
#
#   # Deprecated compatibility input; generated install scripts read APIKEY at runtime.
#   aidef_api_key = ""
#
#   # GCP-specific variables
#   gpu_model                         = "H100"
#   gcp_gke_node_version              = "1.33"
#   gcp_project                       = "your-gcp-project-id"
#   gcp_region                        = "us-central1"
#   gcp_zones                         = []
#   gcp_ssh_public_key_file           = "prerequisites/key-files/gcp_ssh_public_key_existing.pub"
#   gke_gpu_machine_type              = ""   # Auto-selects from gpu_model
#   gke_master_authorized_cidrs       = []
#   gke_pods_secondary_range_name     = "gke-pods"
#   gke_services_secondary_range_name = "gke-services"
#   dns_managed_zone_resource_name    = "aid-hybrid-internal"
# }
