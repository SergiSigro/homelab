
locals {
  ssh_public_keys = [
    trimspace(file(pathexpand(var.ssh_public_key_path))),
    trimspace(file("${path.module}/ansible-wsl.pub"))
  ]
}

module "test" {
  source = "./modules/lxc"

  node_name       = var.proxmox_node_name
  hostname        = "terraform-test"
  vm_id           = 100
  cpu_cores       = 1
  memory_mb       = 512
  disk_gb         = 4
  ipv4_address    = "dhcp"
  ssh_public_keys = local.ssh_public_keys
}

module "pihole" {
  source = "./modules/lxc"

  node_name       = var.proxmox_node_name
  hostname        = "pihole"
  vm_id           = 101
  cpu_cores       = 1
  memory_mb       = 1024
  disk_gb         = 8
  ipv4_address    = "192.168.1.60/24"
  gateway         = "192.168.1.1"
  dns_servers     = ["1.1.1.1"]
  ssh_public_keys = local.ssh_public_keys

  description = "Pi-hole DNS - Managed by Terraform"
  tags        = ["terraform", "dns", "pihole"]
}

module "grafana" {
  source = "./modules/lxc"

  node_name       = var.proxmox_node_name
  hostname        = "grafana"
  vm_id           = 102
  cpu_cores       = 1
  memory_mb       = 1024
  disk_gb         = 8
  ipv4_address    = "192.168.1.61/24"
  gateway         = "192.168.1.1"
  dns_servers     = ["1.1.1.1"]
  ssh_public_keys = local.ssh_public_keys

  description = "Grafana - Managed by Terraform"
  tags        = ["terraform", "monitoring", "grafana"]
}

module "prometheus" {
  source = "./modules/lxc"

  node_name       = var.proxmox_node_name
  hostname        = "prometheus"
  vm_id           = 103
  cpu_cores       = 2
  memory_mb       = 2048
  disk_gb         = 16
  ipv4_address    = "192.168.1.62/24"
  gateway         = "192.168.1.1"
  dns_servers     = ["1.1.1.1"]
  ssh_public_keys = local.ssh_public_keys

  description = "Prometheus - Managed by Terraform"
  tags        = ["terraform", "monitoring", "prometheus"]
}

