# Homelab

A single Proxmox server running the services I use every day. Everything is
described in code: Terraform creates the containers, Ansible configures them.
It's a learning environment, built to practice the things a Linux / network
admin does: access control, firewalls, secrets, monitoring and backups.

## How it fits together

```mermaid
flowchart LR
    me[My devices] -->|Tailscale| gw[Gateway: Tailscale + Traefik TLS]
    gw --> svc[Services: Homepage, Vikunja, Memos, Firefly III, CouchDB, Cairn]
    gw --> mon[Monitoring: Prometheus, Grafana, Loki]
    vault[HashiCorp Vault] -.secrets.-> svc
    pve[Proxmox host] -->|nightly vzdump| bk[(Backups)]
    pve -->|events| tg[Telegram alerts]
```

## What's inside

- **Access**: no ports open to the internet. Everything goes through a Tailscale
  gateway and Traefik with TLS certificates.
- **Firewall as code**: each container has default-deny inbound rules in Terraform;
  sensitive hosts also run nftables.
- **Secrets**: stored in HashiCorp Vault; each service gets its own scoped token.
  Nothing secret lives in this repo.
- **Backups**: nightly vzdump with Telegram notifications. Restore has been tested.
- **Monitoring**: Prometheus, Grafana and Loki, plus an external Healthchecks.io ping.
- **Boot order**: gateway, then Vault, then everything else.
- **NOC lab**: a Debian VM I break on purpose to practice troubleshooting.

## Layout

```
infra/terraform/   containers, VMs and their firewall rules (bpg/proxmox)
infra/ansible/     one role per service, plus common, pve, gateway, traefik, vault
```

## Running it

```bash
cd infra/terraform && terraform apply
cd ../ansible && ansible-playbook hosts.yml
```

Values that identify my network (tailnet name, Telegram chat ID) are passed through
environment variables and Terraform variables, not stored here.
