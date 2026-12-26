#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "$BASH_SOURCE")/.." && pwd)"
AGENT_CONFIG="/var/ossec/etc/ossec.conf"

for scenario_file in ssh-failures.log sudo-review.log; do
  if [[ ! -f "$ROOT_DIR/sample-logs/$scenario_file" ]]; then
    echo "Missing sample log: $ROOT_DIR/sample-logs/$scenario_file" >&2
    exit 1
  fi
done

sudo install -d -o root -g root -m 0755 /var/log/mini-soc-lab
for log_file in ssh-failures.log sudo-review.log; do
  target_file="/var/log/mini-soc-lab/$log_file"
  sudo touch "$target_file"
  sudo chown root:root "$target_file"
  sudo chmod 0644 "$target_file"
done

sudo python3 - "$AGENT_CONFIG" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
text = path.read_text()
marker = "<!-- Mini SOC Lab sample log collection -->"

if marker not in text:
    closing_tag = "</ossec_config>"
    if closing_tag not in text:
        raise SystemExit(f"Could not find {closing_tag} in {path}")

    block = """  <!-- Mini SOC Lab sample log collection -->
  <localfile>
    <location>/var/log/mini-soc-lab/ssh-failures.log</location>
    <log_format>syslog</log_format>
  </localfile>
  <localfile>
    <location>/var/log/mini-soc-lab/sudo-review.log</location>
    <log_format>syslog</log_format>
  </localfile>
"""

    path.write_text(text.replace(closing_tag, block + closing_tag, 1))
PY

sudo systemctl restart wazuh-agent
echo "Wazuh agent now monitors /var/log/mini-soc-lab/*.log"
