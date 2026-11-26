terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.66"
    }
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "vault" {
  address          = "https://${var.gateway_fqdn}:8200"
  skip_child_token = true

  auth_login {
    path = "auth/approle/login"
    parameters = {
      role_id   = var.vault_role_id
      secret_id = var.vault_secret_id
    }
  }
}

provider "proxmox" {
  endpoint  = "https://100.120.230.87:8006/"
  api_token = ephemeral.vault_kv_secret_v2.proxmox.data["api_token"]
  insecure  = true

  ssh {
    agent    = true
    username = "root"
  }
}

provider "proxmox" {
  alias    = "root_session"
  endpoint = "https://100.120.230.87:8006/"
  username = "root@pam"
  password = ephemeral.vault_kv_secret_v2.proxmox_root.data["password"]
  insecure = true
}


ephemeral "vault_kv_secret_v2" "proxmox" {
  mount = "secret"
  name  = "proxmox/terraform"
}


ephemeral "vault_kv_secret_v2" "proxmox_root" {
  mount = "secret"
  name  = "proxmox/root-session"
}
