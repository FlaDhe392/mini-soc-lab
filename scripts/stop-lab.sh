#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd -- "$(dirname -- "$BASH_SOURCE")/.." && pwd)"
STACK_DIR="$ROOT_DIR/.lab-runtime/wazuh-docker/single-node"
if [[ ! -f "$STACK_DIR/docker-compose.yml" ]]; then
  echo "Run ./scripts/setup-wazuh.sh first." >&2
  exit 1
fi
cd "$STACK_DIR"
sudo docker compose down
