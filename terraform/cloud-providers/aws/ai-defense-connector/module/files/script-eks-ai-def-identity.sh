#!/usr/bin/env bash

SCRIPTS_DIR="$(cd "$(dirname "$0")" && pwd)"

print_info() { echo -e "\033[0;34m[INFO]\033[0m $1"; }

print_info "Create K8s namespace for AI Defense"
kubectl create namespace ai-defense-onprem || true

print_info "IRSA configuration is managed by Terraform (OIDC provider + IAM roles)."
print_info "Verify the OIDC provider is configured:"
aws eks describe-cluster --name $(kubectl config current-context | awk -F'/' '{print $NF}') --query 'cluster.identity.oidc.issuer' --output text
