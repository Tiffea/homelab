resource "proxmox_virtual_environment_firewall_rules" "immich" {
  node_name = "pve"
  vm_id     = proxmox_virtual_environment_vm.immich.vm_id

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "2283"
    source  = "192.168.1.64"
    comment = "immich only via gateway (traefik)"
  }

  # SSH works only via ProxyJump through pve (ssh -o ProxyJump=root@192.168.1.50 ...).
  # Direct SSH from the Mac over the Tailscale subnet route times out:
  # the guest firewall drops forwarded traffic even though it is SNATed to .50.
  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "22"
    source  = "192.168.1.50"
    comment = "ssh via ProxyJump through pve"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "icmp"
    source  = "192.168.1.50"
    comment = "ping via pve subnet router"
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "9100"
    source  = "192.168.1.63"
    comment = "prometheus scrapes node_exporter"
  }

  rule {
    type    = "out"
    action  = "ACCEPT"
    proto   = "tcp"
    dport   = "3100"
    dest    = "192.168.1.63"
    comment = "alloy pushes logs to loki"
  }

  rule {
    type    = "out"
    action  = "DROP"
    dest    = "192.168.1.0/24"
    comment = "no access to LAN"
  }
}

resource "proxmox_virtual_environment_firewall_options" "immich" {
  node_name     = "pve"
  vm_id         = proxmox_virtual_environment_vm.immich.vm_id
  enabled       = true
  input_policy  = "DROP"
  output_policy = "ACCEPT"

  depends_on = [proxmox_virtual_environment_firewall_rules.immich]
}