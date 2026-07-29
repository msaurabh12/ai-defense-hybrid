# #################################################################
# # Cisco AI Defense Hybrid Connector - AWS/EKS Example
# #
# # This is an example showing how to call the AWS AI Defense
# # module from the project root directory.
# #
# # To use this example:
# #   1. Uncomment all lines below (remove the leading "# ")
# #   2. Update the variable values to match your environment
# #   3. Run: terraform init && terraform plan && terraform apply
# #
# # For other providers (Azure/GCP) or multi-cloud deployments,
# # see the examples/ directory.
# #################################################################
#
# terraform {
#   required_version = ">= 1.5.0"
#
#   required_providers {
#     aws = {
#       source  = "hashicorp/aws"
#       version = "~> 5.0"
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
#     http = {
#       source  = "hashicorp/http"
#       version = "~> 3.0"
#     }
#   }
# }
#
# provider "aws" {
#   region = "us-east-1"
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
# # AWS / EKS AI Defense Module
# #################################################################
#
# module "aws" {
#   source = "./module"
#
#   # Common variables
#   name_prefix        = "ai-def"
#   vpc_cidr           = "10.200.0.0/16"
#   subnet_netmask     = 24
#   gpu_node_pool_name = "aidefnp1"
#   gpu_node_count     = 4
#   ingress_ip         = "10.200.3.100"
#   dns_zone_name      = "gruveai.com"
#   dns_record_name    = "aid-rte-eks"
#   dns_record_ttl     = 60
#   tags = {
#     "Project"     = "Cisco-AI-Defense-EKS"
#     "Deployed By" = "Terraform"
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
#   # AWS-specific variables
#   gpu_model             = "H100"
#   aws_region            = "us-east-1"
#   eks_gpu_instance_type = ""     # Auto-selects from gpu_model
#   eks_cluster_version   = "1.31"
#   eks_master_authorized_cidrs = []
# }
