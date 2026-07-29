#!/usr/bin/env bash

# Color codes for output formatting
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

set -e  # Exit on any error

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_info "Connect to AI Def AKS Cluster"
bash script-aks-connect.sh

print_info "Add Required 'dps' Label to AKS Nodes"
mapfile -t node_names < <(kubectl get nodes --no-headers -o custom-columns=":metadata.name")
kubectl label nodes ${node_names[0]} ${node_names[1]} ${node_names[2]} node_group=dps

print_info "Create AI Def Ingress Certificates"
bash script-aks-ai-def-create-cert.sh

print_info "NVIDIA Helm Repo Config"
helm repo add nvidia https://helm.ngc.nvidia.com/nvidia \
    && helm repo update

print_info "NVIDIA Operator Install"
helm install --wait --generate-name \
    -n nvidia-gpu-operator --create-namespace \
    nvidia/gpu-operator \
    --version=v24.6.2

print_info "Install Cert Manager"
helm repo add jetstack https://charts.jetstack.io --force-update
helm install \
  cert-manager jetstack/cert-manager \
  --namespace cert-manager \
  --create-namespace \
  --version v1.18.2 \
  --set crds.enabled=true

print_info "Install KServe-CRD"
helm upgrade --install kserve-crd oci://ghcr.io/kserve/charts/kserve-crd \
   --version v0.15.0 --namespace kserve \
   --create-namespace \
   --wait

print_info "Install KServe"
helm install kserve oci://ghcr.io/kserve/charts/kserve \
   --namespace kserve \
   --create-namespace  \
   --version v0.15.0 \
   -f cisco-ai-def-prereq-scripts/aid-kserve-values.yaml

