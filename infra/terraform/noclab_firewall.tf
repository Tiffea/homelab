resource "proxmox_virtual_environment_firewall_rules" "noclab" {
  node_name = "pve"
  vm_id     = proxmox_virtual_environment_vm.noclab.vm_id

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "22"
    source  = "192.168.1.50"
    comment = "ssh via pve subnet router"
  }

  rule {
    type    = "out"
    action  = "ACCEPT"
    proto   = "icmp"
    dest    = "192.168.1.1"
    comment = "ping gateway"
  }

  rule {
    type    = "out"
    action  = "DROP"
    dest    = "192.168.1.0/24"
    comment = "no access to LAN"
  }
}

resource "proxmox_virtual_environment_firewall_options" "noclab" {
  node_name     = "pve"
  vm_id         = proxmox_virtual_environment_vm.noclab.vm_id
  enabled       = true
  input_policy  = "DROP"
  output_policy = "ACCEPT"

  depends_on = [proxmox_virtual_environment_firewall_rules.noclab]
}