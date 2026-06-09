#################################################################
# Cisco AI Defense Hybrid Connector - AWS/EKS Script Generation
#
# Generates all deployment scripts from templates and copies
# static support files into the root-relative scripts/aws/
# directory. All scripts are ready to run after `terraform apply`.
#################################################################

locals {
  scripts_dir = "${path.root}/scripts/aws"
}

#################################################################
# Templated Scripts
#################################################################

resource "local_file" "eks_connect_script" {
  depends_on = [aws_eks_cluster.main]

  content = templatefile("${path.module}/templates/script-eks-connect.sh.tftpl", {
    eks_cluster = aws_eks_cluster.main.name
    aws_region  = var.aws_region
  })
  filename        = "${local.scripts_dir}/script-eks-connect.sh"
  file_permission = "0755"
}

resource "local_file" "eks_alb_script" {
  depends_on = [aws_eks_cluster.main]

  content = templatefile("${path.module}/templates/script-eks-alb.sh.tftpl", {
    eks_cluster             = aws_eks_cluster.main.name
    aws_region              = var.aws_region
    aws_vpc                 = module.vpc.vpc.id
    alb_controller_role_arn = aws_iam_role.alb_controller.arn
  })
  filename        = "${local.scripts_dir}/script-eks-alb.sh"
  file_permission = "0755"
}

resource "local_file" "eks_kgw_script" {
  depends_on = [aws_eks_cluster.main]

  content = templatefile("${path.module}/templates/script-eks-ai-def-kgw.sh.tftpl", {
    service_ip = var.ingress_ip
    hostname   = var.dns_record_name
    domain     = var.dns_zone_name
  })
  filename        = "${local.scripts_dir}/script-eks-ai-def-kgw.sh"
  file_permission = "0755"
}

resource "local_file" "eks_create_cert_script" {
  depends_on = [aws_eks_cluster.main]

  content = templatefile("${path.module}/templates/script-eks-ai-def-create-cert.sh.tftpl", {
    service_ip             = var.ingress_ip
    hostname               = var.dns_record_name
    domain                 = var.dns_zone_name
    use_custom_certificate = var.use_custom_certificate ? "true" : "false"
  })
  filename        = "${local.scripts_dir}/script-eks-ai-def-create-cert.sh"
  file_permission = "0755"
}

resource "local_file" "eks_combined_script" {
  depends_on = [aws_eks_cluster.main]

  content = templatefile("${path.module}/templates/script-eks-ai-def-combined.sh.tftpl", {
    scripts_dir = local.scripts_dir
  })
  filename        = "${path.root}/script-eks-ai-def-combined.sh"
  file_permission = "0755"
}

#################################################################
# Static Files Copied to Scripts Directory
#################################################################

resource "local_file" "cluster_prep" {
  content         = file("${path.module}/files/script-eks-ai-def-cluster-prep.sh")
  filename        = "${local.scripts_dir}/script-eks-ai-def-cluster-prep.sh"
  file_permission = "0755"
}

resource "local_file" "identity_script" {
  content         = file("${path.module}/files/script-eks-ai-def-identity.sh")
  filename        = "${local.scripts_dir}/script-eks-ai-def-identity.sh"
  file_permission = "0755"
}

resource "local_file" "install_script" {
  content = templatefile("${path.module}/templates/script-eks-ai-def-install.sh.tftpl", {
    aidef_api_key      = var.aidef_api_key != "" ? var.aidef_api_key : "<Insert AI Def Install API Key>"
    install_script_dir = "${path.root}/prerequisites/aidef-install-script"
  })
  filename        = "${local.scripts_dir}/script-eks-ai-def-install.sh"
  file_permission = "0755"
}

resource "local_file" "monitoring_script" {
  content         = file("${path.module}/files/script-eks-ai-def-monitoring.sh")
  filename        = "${local.scripts_dir}/script-eks-ai-def-monitoring.sh"
  file_permission = "0755"
}

resource "local_file" "kserve_values" {
  content         = file("${path.module}/files/aid-kserve-values.yaml")
  filename        = "${local.scripts_dir}/aid-kserve-values.yaml"
  file_permission = "0644"
}

resource "local_file" "nvidia_values" {
  content         = file("${path.module}/files/aid-nvidia-operator-values.yaml")
  filename        = "${local.scripts_dir}/aid-nvidia-operator-values.yaml"
  file_permission = "0644"
}

resource "local_file" "kgw_config" {
  content         = file("${path.module}/files/eks-ingress-kgw-config.yaml")
  filename        = "${local.scripts_dir}/eks-ingress-kgw-config.yaml"
  file_permission = "0644"
}

resource "local_file" "otel_values" {
  content         = file("${path.module}/files/otel-collector-values-aws.yaml")
  filename        = "${local.scripts_dir}/otel-collector-values-aws.yaml"
  file_permission = "0644"
}

#################################################################
# Custom Certificate Files (BYOC)
#################################################################

resource "local_file" "custom_cert_public" {
  count           = var.use_custom_certificate ? 1 : 0
  content         = var.custom_cert_public
  filename        = "${local.scripts_dir}/key-files/aid-rte-onprem.crt"
  file_permission = "0600"
}

resource "local_sensitive_file" "custom_cert_private" {
  count           = var.use_custom_certificate ? 1 : 0
  content         = var.custom_cert_private
  filename        = "${local.scripts_dir}/key-files/aid-rte-onprem.key"
  file_permission = "0600"
}
