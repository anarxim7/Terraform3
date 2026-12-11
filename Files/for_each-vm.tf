variable "each_vm" {
  description = "Имена, vCPU, RAM и размеры дисков ВМ для баз данных."
  type = list(object({
    vm_name     = string
    cpu         = number
    ram         = number
    disk_volume = number
  }))
  default = [
    {
      vm_name     = "main"
      cpu         = 4
      ram         = 4
      disk_volume = 20
    },
    {
      vm_name     = "replica"
      cpu         = 2
      ram         = 2
      disk_volume = 10
    }
  ]
}

resource "yandex_compute_instance" "db" {
  for_each = { for vm in var.each_vm : vm.vm_name => vm }

  name        = each.key
  platform_id = var.vm_platform_id
  zone        = yandex_vpc_subnet.develop.zone

  resources {
    cores  = each.value.cpu
    memory = each.value.ram
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.task2_ubuntu.id
      type     = var.vm_boot_disk_type
      size     = each.value.disk_volume
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.develop.id
  }

  scheduling_policy {
    preemptible = true
  }

  metadata = local.vm_metadata
}
