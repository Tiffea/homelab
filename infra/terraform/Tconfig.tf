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

provider "proxmox" {
  endpoint  = "https://100.120.230.87:8006/api2/json"
  api_token = ephemeral.vault_kv_secret_v2.proxmox.data["api_token"]
  insecure  = true
}

provider "vault" {
  address          = "http://192.168.1.61:8200"
  skip_child_token = true
}

ephemeral "vault_kv_secret_v2" "proxmox" {
  mount = "secret"  #bc in vault it is "-path=secret"
  name  = "proxmox" #in vault "put secret/proxmox"
}

