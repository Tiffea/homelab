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
}

resource "proxmox_virtual_environment_firewall_options" "cairn" {
  node_name     = "pve"
  vm_id         = proxmox_virtual_environment_container.cairn.vm_id
  enabled       = true
  input_policy  = "DROP"
  output_policy = "ACCEPT"

  depends_on = [proxmox_virtual_environment_firewall_rules.cairn]
}
