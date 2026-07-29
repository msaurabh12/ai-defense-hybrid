#!/usr/bin/env bash

set -e

SCRIPTS_DIR="$(cd "$(dirname "$0")" && pwd)"

# Color codes for output formatting
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

if [[ -z "${APIKEY:-}" ]]; then
  read -rsp "AI Defense API key: " APIKEY
  echo
  export APIKEY
fi

if [[ -z "$APIKEY" ]]; then
  echo -e "${RED}[ERROR]${NC} APIKEY has not been set."
  exit 1
fi

print_info "Complete Installation of AI Defense"
bash "$SCRIPTS_DIR/aidefense-connector-installation.sh" \
  --apikey "$APIKEY"
