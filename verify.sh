#!/usr/bin/env bash
set -euo pipefail

ANSIBLE="/opt/ansible/venv/bin/ansible"

if [ ! -x "$ANSIBLE" ]; then
  echo "ERROR: Ansible executable not found: $ANSIBLE"
  exit 1
fi

"$ANSIBLE" --version
echo
"$ANSIBLE" localhost -i localhost, -c local -m ping
