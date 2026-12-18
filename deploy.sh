#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "$ROOT/terraform"
terraform apply "$@"

OUTPUTS="$(terraform output -json)"

cd "$ROOT/ansible"
{
  echo "[myhosts]"
  jq -r '.node_ips.value[], .control_plane_ip.value' <<<"$OUTPUTS"
  echo
  echo "[myhosts:vars]"
  echo "ansible_user=fedora"
  echo "ansible_become=true"
} > inventory.ini

ANSIBLE_CONFIG=ansible.cfg ansible-playbook -i inventory.ini playbook.yaml
