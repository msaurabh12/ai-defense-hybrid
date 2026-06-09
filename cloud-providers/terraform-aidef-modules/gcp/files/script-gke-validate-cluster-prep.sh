#!/usr/bin/env bash
# Cisco AI Defense Hybrid Connector - GKE Cluster Prep Validation
#
# Validates that GPU resources are properly registered on GKE nodes
# and that the required node labels are present.

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

set -e

print_info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }

print_info "Validate NVIDIA GPUs via GKE Accelerator Label"
kubectl get nodes -l cloud.google.com/gke-accelerator \
  -o custom-columns=\
NAME:.metadata.name,\
GPU_TYPE:.metadata.labels.cloud\\.google\\.com/gke-accelerator,\
GPU_COUNT:.status.capacity.nvidia\\.com/gpu

print_info "Validate GPU Resource Capacity in Node Status"
kubectl get nodes -l cloud.google.com/gke-accelerator -o json | \
  python3 -c "
import json, sys
data = json.load(sys.stdin)
for node in data.get('items', []):
    name = node['metadata']['name']
    cap = node.get('status', {}).get('capacity', {})
    gpu = cap.get('nvidia.com/gpu', '0')
    print(f'  {name}: nvidia.com/gpu = {gpu}')
"

print_info "Nodes with 'dps' node label (node_group=dps)"
kubectl get nodes \
  -o custom-columns=NAME:.metadata.name,NODE_GROUP:.metadata.labels.node_group

print_success "Cluster validation complete."
