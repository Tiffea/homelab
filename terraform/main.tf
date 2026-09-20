terraform {
  required_providers {
    proxmox = {
        source = "bpg/proxmox"
        version = "~> 0.66"
    }
  }
}

provider "proxmox" {
  endpoint = "https://100.120.230.87:8006/api2/json"
  api_token = var.proxmox_api_token
  insecure = true
}


resource "proxmox_virtual_environment_container" "pve-test_container" {
  node_name = "pve"
  unprivileged = true #not real proxmox root only within current machine
  started = true

  #IaC
  initialization {
    hostname = "tf-test"

    ip_config {
      ipv4 {
        address = "dhcp" #get ip from router
      }
    }
  }

  network_interface {
    name = "eth0"
    bridge = "vmbr0"
  }

  disk {
    datastore_id = "local-lvm"
    size = 4
  }

  cpu {
    cores = 1
  }
  
  memory {
    dedicated = 512
  }

  operating_system {
    template_file_id = "local:vztmpl/debian-12-standard_12.12-1_amd64.tar.zst"
    type = "debian"
  }
}
