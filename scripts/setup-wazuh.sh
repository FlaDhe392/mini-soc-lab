#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "$BASH_SOURCE")/.." && pwd)"
RUNTIME_DIR="$ROOT_DIR/.lab-runtime"
WAZUH_REPO="$RUNTIME_DIR/wazuh-docker"
STACK_DIR="$WAZUH_REPO/single-node"
WAZUH_TAG="v5.0.0"
CERT_TOOL_VERSION="5.0.0"

for command_name in git curl sudo; do
  if ! command -v "$command_name" >/dev/null 2>&1; then
    echo "Missing required command: $command_name" >&2
    exit 1
  fi
done

if ! sudo docker compose version >/dev/null 2>&1; then
  echo "Docker Engine and the Docker Compose plugin must be installed first." >&2
  exit 1
fi

if [[ ! -d "$WAZUH_REPO/.git" ]]; then
  mkdir -p "$RUNTIME_DIR"
  git clone --depth 1 --branch "$WAZUH_TAG" \
    https://github.com/wazuh/wazuh-docker.git "$WAZUH_REPO"
fi

if [[ ! -f "$STACK_DIR/docker-compose.yml" ]]; then
  echo "The pinned Wazuh single-node stack was not found at $STACK_DIR." >&2
  exit 1
fi

sudo sysctl -w vm.max_map_count=262144 >/dev/null

cat > "$STACK_DIR/config.yml" <<'CONFIG'
nodes:
  indexer:
    - name: wazuh.indexer
      dns: "wazuh.indexer"
  manager:
    - name: wazuh.manager
      dns: "wazuh.manager"
  dashboard:
    - name: wazuh.dashboard
      dns: "wazuh.dashboard"
CONFIG

if [[ ! -f "$STACK_DIR/wazuh-certs-tool.sh" ]]; then
  curl -fsS -o "$STACK_DIR/wazuh-certs-tool.sh" \
    "https://packages.wazuh.com/production/5.x/installation-assistant/wazuh-certs-tool-$CERT_TOOL_VERSION.sh"
fi

if [[ ! -f "$STACK_DIR/config/root-ca/certs/root-ca.pem" ]]; then
  (
    cd "$STACK_DIR"
    sudo bash ../tools/utils/deployment/certificates-conf.sh --cert --copy --priv
  )
fi

if [[ ! -f "$STACK_DIR/config/credentials/indexer.env" ]]; then
  (
    cd "$STACK_DIR"
    sudo bash ../tools/utils/deployment/credentials-conf.sh
  )
fi

echo "Wazuh setup is ready. Start the stack with bash scripts/start-lab.sh"
echo "The generated credentials are in $STACK_DIR/config/credentials/indexer.env"
