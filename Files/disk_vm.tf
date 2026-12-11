variable "storage_vm" {
  description = "Параметры ВМ storage."

  type = object({
    name             = string
    cpu              = number
    ram              = number
    boot_disk_volume = number
    data_disk_count  = number
    data_disk_volume = number
    data_disk_type   = string
  })

  default = {
    name             = "storage"
    cpu              = 2
    ram              = 2
    boot_disk_volume = 10
    data_disk_count  = 3
    data_disk_volume = 1
    data_disk_type   = "network-hdd"
  }
}

resource "yandex_compute_disk" "storage_data" {
  count = var.storage_vm.data_disk_count

  name = "${var.storage_vm.name}-disk-${count.index + 1}"
  zone = yandex_vpc_subnet.develop.zone
  type = var.storage_vm.data_disk_type
  size = var.storage_vm.data_disk_volume
}

resource "yandex_compute_instance" "storage" {
  name        = var.storage_vm.name
  platform_id = var.vm_platform_id
  zone        = yandex_vpc_subnet.develop.zone

  resources {
    cores  = var.storage_vm.cpu
    memory = var.storage_vm.ram
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.task2_ubuntu.id
      type     = var.vm_boot_disk_type
      size     = var.storage_vm.boot_disk_volume
    }
  }

  dynamic "secondary_disk" {
    for_each = yandex_compute_disk.storage_data

    content {
      disk_id     = secondary_disk.value.id
      device_name = secondary_disk.value.name
      auto_delete = false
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
