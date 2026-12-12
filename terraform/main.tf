variable "amount" {
  description = "The number of machines to create."
  type        = number
  default     = 3
}

variable "image" {
  description = "OrbStack image for the machines."
  type        = string
  default     = "fedora:44"
}

variable "arch" {
  description = "Machine architecture, arm64 or amd64 (Rosetta)."
  type        = string
  default     = "arm64"
}

resource "orbstack_machine" "node" {
  count      = var.amount
  name       = "pb-terraform-${format("%02d", count.index + 1)}"
  image      = var.image
  arch       = var.arch
  username   = "ansible"
  memory_mib = 1024
  cloud_init = <<-EOT
    #cloud-config
    packages:
      - python3
  EOT
}

# Everything Ansible needs to connect to the machines.
output "hosts" {
  description = "Connection details per machine."
  value = {
    for m in orbstack_machine.node : m.name => {
      host     = m.ssh_host
      user     = m.ssh_user
      key      = m.ssh_private_key_file
      ssh_conf = m.ssh_config_file
    }
  }
}
