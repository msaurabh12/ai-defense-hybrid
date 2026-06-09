#!/usr/bin/env bash
# Cisco AI Defense Hybrid Connector - EKS Cluster Preparation
#
# Labels GPU nodes with node_group=dps, installs NVIDIA GPU Operator,
# cert-manager, KServe CRDs, and KServe into the cluster.
# Run this script after connecting to the cluster with
# script-eks-connect.sh.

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

print_info "Add Required 'dps' Label to EKS GPU Node Group Nodes"
mapfile -t node_names < <(kubectl get nodes -l eks.amazonaws.com/nodegroup --no-headers -o custom-columns=":metadata.name")
if [ ${#node_names[@]} -eq 0 ]; then
    echo -e "${YELLOW}[WARN]${NC} No EKS managed node group nodes found. Falling back to all nodes."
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

print_info "Set gp2 StorageClass as default"
kubectl patch storageclass gp2 \
    -p '{"metadata": {"annotations": {"storageclass.kubernetes.io/is-default-class": "true"}}}'

print_success "Cluster preparation complete."
