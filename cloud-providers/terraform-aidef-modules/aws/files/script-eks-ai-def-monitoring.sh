#!/usr/bin/env bash

SCRIPTS_DIR="$(cd "$(dirname "$0")" && pwd)"

print_info() { echo -e "\033[0;34m[INFO]\033[0m $1"; }

print_info "Install OTel Collector (AWS ADOT)"
helm repo add open-telemetry https://open-telemetry.github.io/opentelemetry-helm-charts
helm repo update
helm install otel-collector open-telemetry/opentelemetry-collector \
  --namespace monitoring --create-namespace \
  -f "$SCRIPTS_DIR/otel-collector-values-aws.yaml"
