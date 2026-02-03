output "container_ips" {
  value = {
    for c in proxmox_lxc.debian_nodes : c.hostname => c.network[0].ip
  }
}