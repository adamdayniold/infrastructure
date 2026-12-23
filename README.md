# Infrastructure

Terraform code for my personal DigitalOcean lab. It creates one Ubuntu droplet
and a firewall, with the state stored in HCP Terraform. The server itself is
configured by a separate Ansible repo (see below).

## What it sets up

Defined in [`digitalocean/main.tf`](digitalocean/main.tf):

- 1 droplet `crud-mongo`: Ubuntu 24.04, `s-1vcpu-1gb`, region `sgp1`,
  tagged `crud-mongodb` and `stage`
- 1 firewall: inbound TCP 22 (SSH), 80 (HTTP) and 443 (HTTPS) from anywhere,
  outbound TCP and UDP to anywhere
- Looks up an existing SSH key in my DigitalOcean account (named
  `Adam-Macbook`) and installs it on the droplet
- Outputs the droplet's public IPv4 address

## Prerequisites

- Terraform `>= 1.0.0` (DigitalOcean provider `~> 2.0`)
- A DigitalOcean account, an API token, and an SSH key uploaded to the account
  with the name used in `main.tf`
- An HCP Terraform account with the organization and workspace named in the
  `cloud` block of `main.tf`

## How to run it

```bash
cd digitalocean
terraform login                       # once, for HCP Terraform
export DIGITALOCEAN_TOKEN="<your token>"
terraform init
terraform plan
terraform apply                       # creates billable resources
```

To check the code without any account or credentials:

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## GitHub Actions

The deploy and destroy workflows are **manual only** (`workflow_dispatch`). Run them from the
Actions tab. They need the repo secrets `DIGITALOCEAN_TOKEN` and `TF_API_TOKEN`.

- `do-deploy.yaml`: `terraform apply -auto-approve`
- `do-destroy.yaml`: `terraform destroy -auto-approve`

A third workflow, `terraform-check.yaml`, runs `terraform fmt -check` and `terraform validate` on every push and pull request. It needs no secrets and never touches DigitalOcean.

## Related repo

Server configuration (Docker, nginx, firewall on the host) is in
[configuration](https://github.com/adamdayniold/configuration).

## Limits

- Personal lab, **not production**. The HCP workspace is named
  `crud-mongodb-production`, but the droplet is tagged `stage`.
- SSH (port 22) is open to the whole internet. An SSH key is installed on the droplet.
  I did not harden SSH further
- Ports 80 and 443 are open, but HTTPS is not set up.
- Single droplet: no high availability, backups or monitoring.
- The firewall allows outbound TCP and UDP (UDP is needed for DNS and time
  sync). The UDP rule was added after the September run and has never been
  applied, so it is untested.
- Deployment is manual-only so the lab cannot create costs by accident.
- I ran `terraform apply` successfully on September 2026 (the droplet was created).
- The droplet from the September run has been destroyed. Nothing is running.
- No automated tests. Only `terraform fmt` and `validate` have been run.
- The destroy confirmation was added after the droplet was destroyed, so
  it has not been run.

## Decisions

- State is kept in HCP Terraform, so no state files live in this repo.
- Deploy and destroy are manual-only, because the DigitalOcean free tier ended
  and I do not want pushes to create billable resources.
- SSH is left open because the Ansible workflow runs on GitHub-hosted runners
  whose IP addresses change.
- Removed unused commented-out code (an earlier `tfe_workspace` attempt).
- Outbound UDP is allowed alongside TCP, because DNS and time sync need it.
- The destroy workflow needs the text `destroy` typed in as an input before
  it runs.
- The workspace name `crud-mongodb-production` and the droplet tag
  `stage` are left as they are. This is a personal lab, not a production
  system.

Licensed under the MIT License. See [LICENSE](LICENSE).
