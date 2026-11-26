variable "noclab_datastore" {
  type = string
}

variable "noclab_ip" {
  type = string
}

variable "noclab_ssh_pubkey_path" {
  type = string
}

variable "noclab_console_password" {
  type      = string
  sensitive = true
}

resource "proxmox_virtual_environment_download_file" "debian13_cloud" {
  provider     = proxmox.root_session
  node_name    = "pve"
  datastore_id = "local"
  content_type = "iso"
  url          = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-genericcloud-amd64.qcow2"
  file_name    = "debian-13-genericcloud-amd64.img"
  overwrite    = false
}

resource "proxmox_virtual_environment_vm" "noclab" {
  name      = "noc-lab"
  node_name = "pve"
  vm_id     = 800
  tags      = ["lab"]

  agent {
    enabled = false
  }

  cpu {
    cores = 4
    type  = "x86-64-v2-AES"
  }

  memory {
    dedicated = 2048
  }

  scsi_hardware = "virtio-scsi-single"

  disk {
    datastore_id = var.noclab_datastore
    file_id      = proxmox_virtual_environment_download_file.debian13_cloud.id
    interface    = "scsi0"
    size         = 20
    discard      = "on"
  }

  disk {
    datastore_id = var.noclab_datastore
    interface    = "scsi1"
    size         = 5
    discard      = "on"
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
    datastore_id = var.noclab_datastore

    ip_config {
      ipv4 {
        address = "${var.noclab_ip}/24"
        gateway = "192.168.1.1"
      }
    }

    dns {
      servers = ["1.1.1.1"]
    }

    user_account {
      username = "yan"
      password = var.noclab_console_password
      keys     = [trimspace(file(var.noclab_ssh_pubkey_path))]
    }
  }
}