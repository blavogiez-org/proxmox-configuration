# services d'administration à protéger
# tout est isolé, le seul trafic autorisé sera de caddy vers leurs ports
locals {
  fork_caddy_backends = {
  }
}

resource "proxmox_virtual_environment_firewall_rules" "remote-pbs-s3" {
  node_name    = var.node_name
  container_id = module.remote-pbs-s3.lxc_id

  rule {
    type    = "in"
    action  = "ACCEPT"
    source  = local.caddy_source
    dport   = "8007"
    proto   = "tcp"
    comment = "V caddy vers remote-pbs-s3"
    enabled = true
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    source  = "192.168.10.1/32"
    dport   = "8007"
    proto   = "tcp"
    comment = "V pve1 vers remote-pbs-s3 (backups)"
    enabled = true
  }

  rule {
    type    = "in"
    action  = "ACCEPT"
    source  = "192.168.10.17/32"
    dport   = "8007"
    proto   = "tcp"
    comment = "V nested-pve-backup-recovery-tests vers remote-pbs-s3 (restore)"
    enabled = true
  }

  rule {
    type    = "in"
    action  = "DROP"
    dport   = "8007"
    proto   = "tcp"
    comment = "X tout vers remote-pbs-s3"
    enabled = true
  }

  depends_on = [
    proxmox_virtual_environment_cluster_firewall.cluster,
    proxmox_node_firewall.pve1,
  ]
}

# exemple : 
# locals {
#   fork_caddy_backends = {
#     vaultwarden = {
#       guest_type = "vm"
#       guest_id   = module.vaultwarden.vm_id
#       ports      = ["8000"]
#     }
#     zot = {
#       guest_type = "lxc"
#       guest_id   = module.zot.lxc_id
#       ports      = ["5000"]
#     }
#   }
# }