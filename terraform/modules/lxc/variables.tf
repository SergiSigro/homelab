
variable "node_name" {
  type = string
}

variable "hostname" {
  type = string
}

variable "vm_id" {
  type = number
}

variable "cpu_cores" {
  type    = number
  default = 1
}

variable "memory_mb" {
  type    = number
  default = 512
}

variable "disk_gb" {
  type    = number
  default = 4
}

variable "ipv4_address" {
  type    = string
  default = "dhcp"
}

variable "gateway" {
  type    = string
  default = null
}

variable "dns_servers" {
  type    = list(string)
  default = []
}

variable "ssh_public_keys" {
  type = list(string)
}

variable "description" {
  type    = string
  default = null
}

variable "tags" {
  type    = list(string)
  default = []
}
