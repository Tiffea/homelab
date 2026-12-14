variable "immich_datastore" {
  type = string
}

variable "immich_ip" {
  type = string
}

variable "immich_ssh_pubkey_path" {
  type = string
}

variable "immich_username" {
  type = string
}

resource "proxmox_virtual_environment_vm" "immich" {
  name      = "immich"
  node_name = "pve"
  vm_id     = 106
  tags      = ["app"]

  agent {
    enabled = false
  }

  cpu {
    cores = 4
    type  = "host"
  }

  memory {
    dedicated = 8192
  }

  scsi_hardware = "virtio-scsi-single"

  disk {
    datastore_id = var.immich_datastore
    file_id      = proxmox_virtual_environment_download_file.debian13_cloud.id
    interface    = "scsi0"
    size         = 32
    discard      = "on"
    iothread     = true
  }

  disk {
    datastore_id = var.immich_datastore
    interface    = "scsi1"
    size         = 200
    discard      = "on"
    iothread     = true
    backup       = false
  }

  network_device {
    bridge   = "vmbr0"
    firewall = true
  }

  operating_system {
    type = "l26"
  }

  serial_device {}

  initialization {
    datastore_id = var.immich_datastore

    ip_config {
      ipv4 {
        address = "${var.immich_ip}/24"
        gateway = "192.168.1.1"
      }
    }

    dns {
      servers = ["8.8.8.8"]
    }

    user_account {
      username = var.immich_username
      keys     = [trimspace(file(var.immich_ssh_pubkey_path))]
    }
  }

  started = true
}