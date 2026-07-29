# #################################################################
# # Cisco AI Defense Hybrid Connector - Azure/AKS Example
# #
# # This is an example showing how to call the Azure AI Defense
# # module from the project root directory.
# #
# # To use this example:
# #   1. Uncomment all lines below (remove the leading "# ")
# #   2. Update the variable values to match your environment
# #   3. Run: terraform init && terraform plan && terraform apply
# #
# # For other providers (AWS/GCP) or multi-cloud deployments,
# # see the examples/ directory.
# #################################################################
#
# terraform {
#   required_version = ">= 1.5.0"
#
#   required_providers {
#     azurerm = {
#       source  = "hashicorp/azurerm"
#       version = "~> 4.0"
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
# provider "azurerm" {
#   features {
#     virtual_machine {
#       delete_os_disk_on_deletion    = true
#       skip_shutdown_and_force_delete = true
#     }
#   }
#   subscription_id = "your-azure-subscription-id"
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
# # Azure / AKS AI Defense Module
# #################################################################
#
# module "azure" {
#   source = "./module"
#
#   # Common variables
#   name_prefix        = "ai-def"
#   vpc_cidr           = "10.200.0.0/16"
#   subnet_netmask     = 24
#   gpu_node_pool_name = "aidefnp1"
#   gpu_node_count     = 4
#   admin_username     = "azureadmin"
#   ingress_ip         = "10.200.5.100"
#   dns_zone_name      = "gruveai.com"
#   dns_record_name    = "aid-rte-azure"
#   dns_record_ttl     = 60
#   tags = {
#     "Project"     = "Cisco-AI-Defense-AKS"
#     "Deployed By" = "Terraform"
#   }
#
#   # Existing infrastructure options
#   use_existing_resource_group      = false
#   use_existing_network             = false
#   existing_network_name            = ""
#   use_existing_dns_zone            = false
#   existing_dns_zone_resource_group = ""
#   use_custom_certificate           = local.use_custom_certificate
#   custom_cert_public               = local.custom_cert_public
#   custom_cert_private              = local.custom_cert_private
#
#   # Deprecated compatibility input; generated install scripts read APIKEY at runtime.
#   aidef_api_key = ""
#
#   # Azure-specific variables
#   gpu_model                        = "H100"
#   azure_region                     = "eastus"
#   azure_subscription_id            = "your-azure-subscription-id"
#   azure_resource_group_name        = "AI-Def-RG-1"
#   azure_ssh_key_name               = ""
#   azure_user_managed_identity_name = "aidefcluster"
#   aks_gpu_vm_type                  = ""   # Auto-selects from gpu_model
#   aks_master_authorized_cidrs      = []
# }
