
moved {
  from = proxmox_virtual_environment_container.test
  to   = module.test.proxmox_virtual_environment_container.this
}

moved {
  from = proxmox_virtual_environment_container.pihole
  to   = module.pihole.proxmox_virtual_environment_container.this
}