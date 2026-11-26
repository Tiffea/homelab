
resource "proxmox_virtual_environment_container" "gateway" {
  provider      = proxmox.root_session
  node_name     = "pve"
  unprivileged  = true
  started       = true
  vm_id         = 304
  start_on_boot = true
  tags          = ["system"]
  lifecycle {
    ignore_changes = [device_passthrough]
  }

  initialization {
    hostname = "gateway"

    dns {
      servers = ["8.8.8.8"]
    }

    ip_config {
      ipv4 {
        address = "192.168.1.64/24"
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
    size         = 20
  }

  cpu {
    cores = 2
  }

  memory {
    dedicated = 2048
  }

  operating_system {
    template_file_id = "local:vztmpl/debian-12-standard_12.12-1_amd64.tar.zst"
    type             = "debian"
  }

  startup {
    order    = "1"
    up_delay = "15"
  }

}

