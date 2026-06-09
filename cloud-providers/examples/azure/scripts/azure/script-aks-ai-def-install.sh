#!/usr/bin/env bash

SCRIPTS_DIR="$(cd "$(dirname "$0")" && pwd)"

export APIKEY=<Insert AI Def Hybrid Connector API Key>

# Color codes for output formatting
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_info "Complete Installation of AI Defense"
bash "$SCRIPTS_DIR/aidefense-connector-installation.sh" \
  --apikey $APIKEY
