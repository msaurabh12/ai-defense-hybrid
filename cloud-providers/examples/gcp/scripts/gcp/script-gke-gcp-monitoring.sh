#!/usr/bin/env bash
# Cisco AI Defense Hybrid Connector - GCP OTel Monitoring Setup
#
# Installs the OpenTelemetry Collector via Helm into the
# observability namespace. The Helm values file (with the GCP
# project ID already injected) is placed in the scripts
# directory by Terraform at apply time.

SCRIPTS_DIR="$(cd "$(dirname "$0")" && pwd)"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

set -e

print_info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }

OTEL_NAMESPACE="observability"

print_info "Add OpenTelemetry Helm repository"
helm repo add open-telemetry https://open-telemetry.github.io/opentelemetry-helm-charts
helm repo update

print_info "Install OTel Collector via Helm"
helm upgrade --install otel-collector open-telemetry/opentelemetry-collector \
  --namespace "$OTEL_NAMESPACE" \
  --create-namespace \
  --values "$SCRIPTS_DIR/otel-collector-values-gcp.yaml"

print_success "OTel Collector installation complete."
print_info "Traces  -> Google Cloud Trace"
print_info "Metrics -> Google Cloud Monitoring"
print_info "Logs    -> Google Cloud Logging"
