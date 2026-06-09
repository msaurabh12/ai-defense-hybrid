#!/usr/bin/env bash
# Cisco AI Defense Hybrid Connector - AI Defense Installer
#
# Invokes the Cisco-provided AI Defense connector installation
# script with the deployment API key. Obtain the API key from
# the Cisco AI Defense portal and set it below before running.
#
# Prerequisites:
#   - Cluster connected (script-gke-connect.sh)
#   - Cluster prepared (script-gke-ai-def-cluster-prep.sh)
#   - Workload Identity configured (script-gke-ai-def-identity.sh)
#   - kgateway ingress installed (script-gke-ai-def-kgw.sh)
#   - aidefense-connector-installation.sh present in SCRIPTS_DIR

SCRIPTS_DIR="$(cd "$(dirname "$0")" && pwd)"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
print_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
print_warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }

# Replace the placeholder below with your AI Defense Hybrid Connector API key.
export APIKEY=<Insert AI Def Hybrid Connector API Key>

if [[ "$APIKEY" == "<Insert AI Def Hybrid Connector API Key>" ]]; then
  echo -e "${RED}[ERROR]${NC} APIKEY has not been set. Edit this script and replace the placeholder with your API key."
  exit 1
fi

print_info "Complete Installation of AI Defense"
bash "$SCRIPTS_DIR/aidefense-connector-installation.sh" --apikey "$APIKEY"

print_success "AI Defense installation complete."
