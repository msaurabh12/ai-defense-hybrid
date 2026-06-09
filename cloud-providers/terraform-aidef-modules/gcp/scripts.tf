#################################################################
# Cisco AI Defense Hybrid Connector - GCP/GKE Script Generation
#
# Generates all deployment scripts from templates and copies
# static support files into the root-relative scripts/gcp/
# directory. All scripts are ready to run after `terraform apply`.
#
# Templated outputs (depend on cluster values known post-apply):
#   script-gke-connect.sh          - gcloud get-credentials command
#   script-gke-ai-def-kgw.sh      - kgateway + cert-manager + ingress setup
#   otel-collector-values-gcp.yaml - OTel Helm values with project ID injected
#   script-gke-ai-def-combined.sh  - orchestrates all steps in sequence
#
# Static outputs (copied verbatim from files/):
#   script-gke-ai-def-cluster-prep.sh    - GPU verify + cert-manager + KServe
#   script-gke-ai-def-identity.sh        - Workload Identity binding
#   script-gke-ai-def-install.sh         - AI Defense installer invocation
#   script-gke-gcp-monitoring.sh         - OTel collector Helm install
#   script-gke-validate-cluster-prep.sh  - GPU node validation
#   aid-kserve-values.yaml               - KServe Helm values
#   gke-ingress-kgw-config.yaml          - Gateway + HTTPRoute manifests
#   gke-nvidia-gpu-operator-quota.yaml   - ResourceQuota + PriorityClass
#################################################################

locals {
  scripts_dir = "${path.root}/scripts/gcp"
}

#################################################################
# Templated Scripts and Config Files
#################################################################

resource "local_file" "script_gke_connect" {
  depends_on = [google_container_cluster.main]

  content = templatefile(
    "${path.module}/templates/script-gke-connect.sh.tftpl",
    {
      gcp_project = var.gcp_project
      gcp_region  = var.gcp_region
      gke_cluster = google_container_cluster.main.name
    }
  )
  filename        = "${local.scripts_dir}/script-gke-connect.sh"
  file_permission = "0755"
}

resource "local_file" "script_gke_kgw" {
  depends_on = [google_container_cluster.main]

  content = templatefile(
    "${path.module}/templates/script-gke-ai-def-kgw.sh.tftpl",
    {
      gke_service_ip  = var.ingress_ip
      ai_def_hostname = var.dns_record_name
      ai_def_domain   = var.dns_zone_name
    }
  )
  filename        = "${local.scripts_dir}/script-gke-ai-def-kgw.sh"
  file_permission = "0755"
}

resource "local_file" "otel_collector_values_yaml" {
  depends_on = [google_container_cluster.main]

  content = templatefile(
    "${path.module}/templates/otel-collector-values-gcp.yaml.tftpl",
    {
      gcp_project = var.gcp_project
    }
  )
  filename        = "${local.scripts_dir}/otel-collector-values-gcp.yaml"
  file_permission = "0644"
}

resource "local_file" "script_gke_combined" {
  depends_on = [google_container_cluster.main]

  content = templatefile(
    "${path.module}/templates/script-gke-ai-def-combined.sh.tftpl",
    {
      scripts_dir = local.scripts_dir
    }
  )
  filename        = "${local.scripts_dir}/script-gke-ai-def-combined.sh"
  file_permission = "0755"
}

#################################################################
# Static Files Copied to Scripts Directory
#################################################################

resource "local_file" "script_cluster_prep" {
  content         = file("${path.module}/files/script-gke-ai-def-cluster-prep.sh")
  filename        = "${local.scripts_dir}/script-gke-ai-def-cluster-prep.sh"
  file_permission = "0755"
}

resource "local_file" "script_identity" {
  content         = file("${path.module}/files/script-gke-ai-def-identity.sh")
  filename        = "${local.scripts_dir}/script-gke-ai-def-identity.sh"
  file_permission = "0755"
}

resource "local_file" "script_install" {
  content = templatefile("${path.module}/templates/script-gke-ai-def-install.sh.tftpl", {
    aidef_api_key      = var.aidef_api_key != "" ? var.aidef_api_key : "<Insert AI Def Install API Key>"
    install_script_dir = "${path.root}/prerequisites/aidef-install-script"
  })
  filename        = "${local.scripts_dir}/script-gke-ai-def-install.sh"
  file_permission = "0755"
}

resource "local_file" "script_monitoring" {
  content         = file("${path.module}/files/script-gke-gcp-monitoring.sh")
  filename        = "${local.scripts_dir}/script-gke-gcp-monitoring.sh"
  file_permission = "0755"
}

resource "local_file" "script_validate_cluster_prep" {
  content         = file("${path.module}/files/script-gke-validate-cluster-prep.sh")
  filename        = "${local.scripts_dir}/script-gke-validate-cluster-prep.sh"
  file_permission = "0755"
}

resource "local_file" "kserve_values_yaml" {
  content         = file("${path.module}/files/aid-kserve-values.yaml")
  filename        = "${local.scripts_dir}/aid-kserve-values.yaml"
  file_permission = "0644"
}

resource "local_file" "gke_ingress_kgw_config_yaml" {
  content         = file("${path.module}/files/gke-ingress-kgw-config.yaml")
  filename        = "${local.scripts_dir}/gke-ingress-kgw-config.yaml"
  file_permission = "0644"
}

resource "local_file" "gke_nvidia_gpu_operator_quota_yaml" {
  content         = file("${path.module}/files/gke-nvidia-gpu-operator-quota.yaml")
  filename        = "${local.scripts_dir}/gke-nvidia-gpu-operator-quota.yaml"
  file_permission = "0644"
}

#################################################################
# Certificate Creation Script
#################################################################

resource "local_file" "script_gke_create_cert" {
  depends_on = [google_container_cluster.main]

  content = templatefile(
    "${path.module}/templates/script-gke-ai-def-create-cert.sh.tftpl",
    {
      service_ip             = var.ingress_ip
      hostname               = var.dns_record_name
      domain                 = var.dns_zone_name
      use_custom_certificate = var.use_custom_certificate ? "true" : "false"
    }
  )
  filename        = "${local.scripts_dir}/script-gke-ai-def-create-cert.sh"
  file_permission = "0755"
}

#################################################################
# Custom Certificate Files (BYOC)
#################################################################

resource "local_file" "custom_cert_public" {
  count           = var.use_custom_certificate ? 1 : 0
  content         = var.custom_cert_public
  filename        = "${local.scripts_dir}/key-files/aid-rte-gke.crt"
  file_permission = "0600"
}

resource "local_sensitive_file" "custom_cert_private" {
  count           = var.use_custom_certificate ? 1 : 0
  content         = var.custom_cert_private
  filename        = "${local.scripts_dir}/key-files/aid-rte-gke.key"
  file_permission = "0600"
}
