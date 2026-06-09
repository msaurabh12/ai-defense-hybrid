#!/usr/bin/env bash
# Cisco AI Defense Hybrid Connector - AKS Cluster Preparation
#
# Labels GPU nodes with node_group=dps, installs NVIDIA GPU Operator,
# cert-manager, KServe CRDs, and KServe into the cluster.
# Run this script after connecting to the cluster with
# script-aks-connect.sh.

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

print_info "Add Required 'dps' Label to AKS GPU Pool Nodes"
mapfile -t node_names < <(kubectl get nodes -l kubernetes.azure.com/agentpool --no-headers -o custom-columns=":metadata.name")
if [ ${#node_names[@]} -eq 0 ]; then
    echo -e "${YELLOW}[WARN]${NC} No AKS agent pool nodes found. Falling back to all nodes."
    mapfile -t node_names < <(kubectl get nodes --no-headers -o custom-columns=":metadata.name")
fi
kubectl label nodes "${node_names[@]}" node_group=dps --overwrite

print_info "NVIDIA Helm Repo Config"
helm repo add nvidia https://helm.ngc.nvidia.com/nvidia && helm repo update

print_info "NVIDIA GPU Operator Install"
helm install --wait --generate-name \
    -n nvidia-gpu-operator --create-namespace \
    nvidia/gpu-operator \
    --version=v24.6.2

print_info "Install Cert Manager"
helm repo add jetstack https://charts.jetstack.io --force-update
helm install cert-manager jetstack/cert-manager \
  --namespace cert-manager \
  --create-namespace \
  --version v1.18.2 \
  --set crds.enabled=true

print_info "Install KServe CRDs"
helm upgrade --install kserve-crd oci://ghcr.io/kserve/charts/kserve-crd \
  --version v0.15.0 --namespace kserve \
  --create-namespace \
  --wait

print_info "Install KServe"
helm install kserve oci://ghcr.io/kserve/charts/kserve \
  --namespace kserve \
  --create-namespace \
  --version v0.15.0 \
  -f "$SCRIPTS_DIR/aid-kserve-values.yaml"

print_success "Cluster preparation complete."
