#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "$BASH_SOURCE")/.." && pwd)"
SCENARIO="$1"

case "$SCENARIO" in
  ssh-failures)
    SOURCE_FILE="$ROOT_DIR/sample-logs/ssh-failures.log"
    TARGET_FILE="/var/log/mini-soc-lab/ssh-failures.log"
    ;;
  sudo-review)
    SOURCE_FILE="$ROOT_DIR/sample-logs/sudo-review.log"
    TARGET_FILE="/var/log/mini-soc-lab/sudo-review.log"
    ;;
  *)
    echo "Usage: bash scripts/replay-scenario.sh {ssh-failures|sudo-review}" >&2
    exit 2
    ;;
esac

if [[ ! -f "$SOURCE_FILE" ]]; then
  echo "Missing sample log: $SOURCE_FILE" >&2
  exit 1
fi

if [[ ! -f "$TARGET_FILE" ]]; then
  echo "Run bash scripts/configure-agent-logs.sh first." >&2
  exit 1
fi

if [[ -s "$TARGET_FILE" ]]; then
  last_byte="$(tail -c 1 "$TARGET_FILE" | od -An -tx1 | tr -d '[:space:]')"
  if [[ "$last_byte" != "0a" ]]; then
    printf '\n' | sudo tee -a "$TARGET_FILE" >/dev/null
  fi
fi

# awk writes one terminating newline per input record, including the last one.
awk '1' "$SOURCE_FILE" | sudo tee -a "$TARGET_FILE" >/dev/null
echo "Appended the $SCENARIO sample events to $TARGET_FILE"
