#!/usr/bin/env bash

CERT="$PWD/key-files/aid-rte-onprem.crt"
KEY="$PWD/key-files/aid-rte-onprem.key"

# Install Gateway API CRDs
kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.4.0/standard-install.yaml

helm upgrade -i --create-namespace \
  --namespace kgateway-system \
  --version v2.1.2 kgateway-crds oci://cr.kgateway.dev/kgateway-dev/charts/kgateway-crds

helm upgrade -i -n kgateway-system kgateway oci://cr.kgateway.dev/kgateway-dev/charts/kgateway \
  --version v2.1.2 --set controller.replicaCount=2

# (Optional) pick a static private IP in your AKS LB subnet
export LB_IP=${ai-def-service-ip}   # <-- set or omit line to let Azure assign one

# See current perms
ls -l "$CERT" "$KEY"
# Tighten perms and ensure your user owns them
sudo chmod 600 "$CERT" "$KEY"
sudo chown $(id -u):$(id -g) "$CERT" "$KEY"

# Directories must be executable to traverse:
sudo chmod +x "$PWD" "$PWD/key-files"

kubectl create secret tls aid-gruveai-tls \
  --cert="$CERT" \
  --key="$KEY" \
  -n ai-defense-onprem

helm upgrade -i cert-manager oci://quay.io/jetstack/charts/cert-manager \
  --version v1.19.2 \
  --namespace cert-manager \
  --create-namespace \
  --set crds.enabled=true \
  --set config.enableGatewayAPI=true

kubectl apply -f cisco-ai-def-prereq-scripts/aks-ingress-kgw-config.yaml

echo "Sleeping for 1 Minute Before Completing Configuration"

sleep 60

kubectl apply -f cisco-ai-def-prereq-scripts/aks-ingress-kgw-config.yaml

kubectl patch svc ai-defense-ingress -n ai-defense-onprem -p '{
  "metadata": {
    "annotations": {
      "service.beta.kubernetes.io/azure-load-balancer-internal": "true",
      "service.beta.kubernetes.io/azure-load-balancer-ipv4": "${ai-def-service-ip}"
    }
  }
}'