#!/usr/bin/env bash
# Cisco AI Defense Hybrid Connector - GKE Cluster Preparation
#
# Labels GPU nodes with node_group=dps, verifies GKE-managed GPU drivers,
# then installs cert-manager, KServe CRDs, and KServe into the cluster.
# Run this script after connecting to the cluster with
# script-gke-connect.sh.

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

print_info "Add Required 'dps' Label to GKE GPU Pool Nodes"
mapfile -t node_names < <(kubectl get nodes -l cloud.google.com/gke-accelerator --no-headers -o custom-columns=":metadata.name")
if [ ${#node_names[@]} -eq 0 ]; then
    echo -e "${YELLOW}[WARN]${NC} No GPU nodes found. Falling back to all nodes."
    mapfile -t node_names < <(kubectl get nodes --no-headers -o custom-columns=":metadata.name")
fi
kubectl label nodes "${node_names[@]}" node_group=dps --overwrite

print_info "Verify GKE-Managed GPU Drivers"
echo "GKE manages GPU drivers automatically via gpu_driver_installation_config."
echo "Checking for NVIDIA GPU resources on nodes..."
kubectl get nodes -l cloud.google.com/gke-accelerator \
  -o custom-columns=\
NAME:.metadata.name,\
GPU_TYPE:.metadata.labels.cloud\\.google\\.com/gke-accelerator,\
GPU_COUNT:.status.capacity.nvidia\\.com/gpu

print_info "Install Cert Manager"
helm repo add jetstack https://charts.jetstack.io --force-update
helm upgrade --install cert-manager jetstack/cert-manager \
  --namespace cert-manager \
  --create-namespace \
  --version v1.19.0 \
  --set crds.enabled=true

print_info "Install KServe CRDs"
helm upgrade --install kserve-crd oci://ghcr.io/kserve/charts/kserve-crd \
  --version v0.15.0 \
  --namespace kserve \
  --create-namespace \
  --wait

print_info "Install KServe"
helm upgrade --install kserve oci://ghcr.io/kserve/charts/kserve \
  --namespace kserve \
  --create-namespace \
  --version v0.15.0 \
  -f "$SCRIPTS_DIR/aid-kserve-values.yaml"

print_success "Cluster preparation complete."
