
resource "proxmox_virtual_environment_container" "test" {
  node_name    = "pve"
  unprivileged = true
  started      = true
  vm_id        = 101
  tags         = ["lab"]
  initialization {
    hostname = "test"

    dns {
      servers = ["8.8.8.8"]
    }

    ip_config {
      ipv4 {
        address = "192.168.1.68/24"
        gateway = "192.168.1.1"
      }
    }
    user_account {
      keys = ["ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM6zSD9zTOD11DJyHo59fSJiw4oVEZG99gWKo5Pobehb ansible-homelab"]
    }

  }

  network_interface {
    name   = "eth0"
    bridge = "vmbr0"
  }

  disk {
    datastore_id = "local-lvm"
    size         = 8
  }

  cpu {
    cores = 1
  }

  memory {
    dedicated = 512
  }

  operating_system {
    template_file_id = "local:vztmpl/debian-12-standard_12.12-1_amd64.tar.zst"
    type             = "debian"
  }
}