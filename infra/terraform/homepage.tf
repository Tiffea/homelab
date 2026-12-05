resource "proxmox_virtual_environment_container" "homepage" {
  provider = proxmox.root_session
  #use root login when authorization
  node_name    = "pve"
  vm_id        = 999
  started      = true
  unprivileged = true
  tags         = ["app","docker"]

  features {
    nesting = true
  }

  operating_system {
    template_file_id = "local:vztmpl/debian-12-standard_12.12-1_amd64.tar.zst"
    type             = "debian"
  }

  cpu {
    cores = 1
  }

  memory {
    dedicated = 512
  }

  disk {
    datastore_id = "local-lvm"
    size         = 8
  }

  network_interface {
    name   = "eth0"
    bridge = "vmbr0"
  }

  initialization {
    hostname = "homepage"

    dns {
      servers = ["8.8.8.8"]
    }

    user_account {
      keys = ["ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM6zSD9zTOD11DJyHo59fSJiw4oVEZG99gWKo5Pobehb ansible-homelab"]
    }

    ip_config {
      ipv4 {
        address = "192.168.1.65/24"
        gateway = "192.168.1.1"
      }
    }
  }

}

#nesting is available to use docker