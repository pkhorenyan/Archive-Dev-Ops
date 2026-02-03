resource "proxmox_lxc" "debian_nodes" {
  count       = var.container_count
  target_node = var.target_node
  hostname    = "debian-node-${count.index + 1}"
  vmid        = "20${count.index + 1}"
  
  ostemplate  = var.template_name
  password    = "stongpassword" # Пароль root
  unprivileged = true

  # Добавляем SSH ключ
  ssh_public_keys = var.ssh_key

  cores  = 1
  memory = 1024

  network {
    name   = "eth0"
    bridge = "vmbr0"
    ip     = "192.168.0.12${count.index + 1}/24"
    gw     = "192.168.0.1"
  }

  rootfs {
    storage = "local-lvm"
    size    = "8G"
  }

}