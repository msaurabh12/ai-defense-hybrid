#!/usr/bin/env bash
# Cisco AI Defense Hybrid Connector - GCP Workload Identity Setup
#
# Creates a GCP Service Account for the AI Defense workload,
# grants the necessary IAM roles, creates the target Kubernetes
# namespace, and binds the K8s default service account to the
# GCP SA via Workload Identity Federation.

SCRIPTS_DIR="$(cd "$(dirname "$0")" && pwd)"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

set -e

print_info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }

PROJECT=$(gcloud config get-value project)
GSA_NAME="aidefcluster"
KSA_NAME="default"
NAMESPACE="ai-defense-onprem"
GCP_IAM_ROLES=(${AIDEF_GCP_IAM_ROLES:-roles/logging.logWriter roles/monitoring.metricWriter roles/cloudtrace.agent})

print_info "Step 1: Create GCP Service Account for AI Defense"
if gcloud iam service-accounts describe "${GSA_NAME}@${PROJECT}.iam.gserviceaccount.com" --project "$PROJECT" &>/dev/null; then
  print_warning "Service account ${GSA_NAME} already exists, skipping creation."
else
  gcloud iam service-accounts create "$GSA_NAME" \
    --display-name="AI Defense Cluster Identity" \
    --project "$PROJECT"
fi

print_info "Step 2: Grant least-privilege GCP IAM roles to AI Defense service account"
for role in "${GCP_IAM_ROLES[@]}"; do
  print_info "Grant $role"
  gcloud projects add-iam-policy-binding "$PROJECT" \
    --member="serviceAccount:${GSA_NAME}@${PROJECT}.iam.gserviceaccount.com" \
    --role="$role" \
    --condition=None \
    --quiet
done

print_info "Step 3: Create Kubernetes namespace"
kubectl create namespace "$NAMESPACE" --dry-run=client -o yaml | kubectl apply -f -

print_info "Step 4: Bind K8s SA to GCP SA via Workload Identity"
gcloud iam service-accounts add-iam-policy-binding \
  "${GSA_NAME}@${PROJECT}.iam.gserviceaccount.com" \
  --role="roles/iam.workloadIdentityUser" \
  --member="serviceAccount:${PROJECT}.svc.id.goog[${NAMESPACE}/${KSA_NAME}]" \
  --project "$PROJECT"

print_info "Step 5: Annotate K8s service account"
kubectl annotate serviceaccount "$KSA_NAME" \
  --namespace "$NAMESPACE" \
  "iam.gke.io/gcp-service-account=${GSA_NAME}@${PROJECT}.iam.gserviceaccount.com" \
  --overwrite

print_success "AI Defense Workload Identity setup complete."
