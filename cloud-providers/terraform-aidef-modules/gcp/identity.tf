#################################################################
# Cisco AI Defense Hybrid Connector - GCP/GKE Identity
#
# Creates a dedicated GCP Service Account for GKE node pool VMs
# and grants the minimum IAM roles needed for node operation,
# logging, monitoring, artifact access, and storage reads.
#
# Workload Identity is enabled at the cluster level (main.tf)
# and configured for AI Defense via the operator scripts.
#################################################################

resource "google_service_account" "gke_node_sa" {
  project      = var.gcp_project
  account_id   = "${var.name_prefix}-gke-node-sa"
  display_name = "GKE Node Service Account for AI Defense"
}

resource "google_project_iam_member" "gke_node_roles" {
  for_each = toset([
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/monitoring.viewer",
    "roles/artifactregistry.reader",
    "roles/storage.objectViewer",
  ])

  project = var.gcp_project
  role    = each.value
  member  = "serviceAccount:${google_service_account.gke_node_sa.email}"
}
