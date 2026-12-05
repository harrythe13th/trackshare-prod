# TrackShare on AWS (Terraform + Ansible)

Prereqs: `terraform`, `ansible`, `rsync`, AWS credentials (`aws configure`).

## Deploy (one-liner, from the repo root)
    bash infra/deploy.sh

## Connect via SSH from any device
- This machine: `ssh -i infra/keys/trackshare.pem ubuntu@<IP>`
- Other devices: copy `infra/keys/trackshare.pem` to them (`chmod 600`), **or** put each device's public key in
  `infra/terraform/terraform.tfvars` under `extra_ssh_public_keys` and re-run `bash infra/deploy.sh`.
- Browser/phone with no key: AWS Console -> EC2 -> Connect -> EC2 Instance Connect.

## Tear down
    bash infra/deploy.sh destroy
