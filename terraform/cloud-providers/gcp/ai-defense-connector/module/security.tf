#################################################################
# Cisco AI Defense Hybrid Connector - GCP/GKE Firewall Rules
#
# Four rules covering the minimum required traffic flows:
#
#   allow-internal       - all protocols within the VPC CIDR to GKE nodes
#   allow-health-checks  - Google health check probe ranges to GKE nodes
#   allow-master-to-nodes - GKE control plane API/kubelet to node pools
#   deny-internet-to-private - implicit-deny override for private-tagged VMs
#################################################################

resource "google_compute_firewall" "allow_internal" {
  name    = "${var.name_prefix}-allow-internal"
  project = var.gcp_project
  network = module.vpc_1.vpc.self_link

  allow {
    protocol = "all"
  }

  source_ranges = [var.vpc_cidr]
  target_tags   = ["gke-node"]
  priority      = 1000

  description = "Allow all traffic from within the VPC CIDR to GKE nodes."
}

resource "google_compute_firewall" "allow_health_checks" {
  name    = "${var.name_prefix}-allow-health-checks"
  project = var.gcp_project
  network = module.vpc_1.vpc.self_link

  allow {
    protocol = "tcp"
  }

  # Google health check and load balancer probe ranges
  source_ranges = [
    "35.191.0.0/16",
    "130.211.0.0/22",
    "209.85.152.0/22",
    "209.85.204.0/22",
  ]
  target_tags = ["gke-node"]
  priority    = 1010

  description = "Allow Google Cloud load balancer health check probes to GKE nodes."
}

resource "google_compute_firewall" "allow_master_to_nodes" {
  name    = "${var.name_prefix}-allow-master-to-nodes"
  project = var.gcp_project
  network = module.vpc_1.vpc.self_link

  allow {
    protocol = "tcp"
    ports    = ["443", "10250", "8443"]
  }

  # GKE control plane master CIDR configured in main.tf private_cluster_config
  source_ranges = ["172.16.0.0/28"]
  target_tags   = ["gke-node"]
  priority      = 1020

  description = "Allow GKE control plane to reach node kubelets and webhook ports."
}

resource "google_compute_firewall" "deny_internet_to_private" {
  name    = "${var.name_prefix}-deny-internet-to-private"
  project = var.gcp_project
  network = module.vpc_1.vpc.self_link

  deny {
    protocol = "all"
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["private-subnet"]
  priority      = 65534

  description = "Deny all inbound internet traffic to instances tagged as private-subnet."
}
