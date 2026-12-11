locals {
  inventory_groups = {
    webservers = yandex_compute_instance.web
    databases  = values(yandex_compute_instance.db)
    storage    = [yandex_compute_instance.storage]
  }
}

resource "local_file" "ansible_inventory" {
  content         = templatefile("${path.module}/hosts.tftpl", { groups = local.inventory_groups })
  filename        = "${abspath(path.module)}/hosts.ini"
  file_permission = "0644"

  lifecycle {
    precondition {
      condition = alltrue(flatten([
        for instances in values(local.inventory_groups) : [
          for vm in instances : try(trimspace(vm.network_interface[0].nat_ip_address) != "", false)
        ]
      ]))
      error_message = "Для inventory необходим внешний IP каждой ВМ. Включи nat."
    }
  }
}
