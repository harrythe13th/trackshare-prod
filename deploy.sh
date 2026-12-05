#!/usr/bin/env bash
# Usage:  bash infra/deploy.sh            -> create AWS infra + configure + deploy
#         bash infra/deploy.sh destroy    -> tear everything down
set -euo pipefail
cd "$(dirname "$0")"
TF="terraform -chdir=terraform"

if [[ "${1:-}" == "destroy" ]]; then
  $TF destroy -auto-approve; exit 0
fi

for bin in terraform ansible-playbook ansible-galaxy ssh rsync; do
  command -v "$bin" >/dev/null || { echo "Missing dependency: $bin"; exit 1; }
done
ansible-galaxy collection install ansible.posix -q

$TF init -input=false
$TF apply -auto-approve -input=false

IP=$($TF output -raw public_ip)
KEY=$(ls "$PWD"/keys/*.pem | head -n1)

echo ">> Waiting for SSH on $IP ..."
until ssh -i "$KEY" -o StrictHostKeyChecking=no -o ConnectTimeout=5 -o BatchMode=yes ubuntu@"$IP" true 2>/dev/null; do sleep 5; done

ANSIBLE_CONFIG=ansible/ansible.cfg ansible-playbook \
  -i terraform/inventory.ini ansible/site.yml \
  -e "{\"extra_ssh_public_keys\": $($TF output -json extra_ssh_public_keys)}"

echo
echo "App : $($TF output -raw app_url)"
echo "SSH : ssh -i infra/keys/$(basename "$KEY") ubuntu@$IP"
