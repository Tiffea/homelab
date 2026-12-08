resource "proxmox_virtual_environment_firewall_rules" "cairn" {
  node_name = "pve"
  vm_id     = proxmox_virtual_environment_container.cairn.vm_id

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "8000"
    source  = "192.168.1.64"
    comment = "cairn only via gateway (traefik)"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "22"
    source  = "192.168.1.50"
    comment = "ssh via pve subnet router"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "8080"
    source  = "192.168.1.63"
    comment = "prometheus scrape cadvisor"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "9100"
    source  = "192.168.1.63"
    comment = "prometheus scrape node_exporter"
  }
}

resource "proxmox_virtual_environment_firewall_options" "cairn" {
  node_name     = "pve"
  vm_id         = proxmox_virtual_environment_container.cairn.vm_id
  enabled       = true
  input_policy  = "DROP"
  output_policy = "ACCEPT"

  depends_on = [proxmox_virtual_environment_firewall_rules.cairn]
}
