variable "vm_platform_id" {
  description = "Платформа YCC для учебных ВМ."
  type        = string
  default     = "standard-v3"
}

variable "vm_image_family" {
  description = "Ubuntu."
  type        = string
  default     = "ubuntu-2204-lts"
}

variable "vm_boot_disk_type" {
  description = "Тип загрузочного диска."
  type        = string
  default     = "network-hdd"
}

variable "vm_ssh_user" {
  description = "Пользователь для подключения по SSH."
  type        = string
  default     = "ubuntu"
}

variable "vm_ssh_public_key_path" {
  description = "Путь к публичному ключу SSH."
  type        = string
  default     = "/home/anarxim/.ssh/id_ed25519_yc_lab.pub"
}

variable "web_vm" {
  description = "Имя, количество и размер одинаковых ВМ."
  type = object({
    name_prefix = string
    count       = number
    cpu         = number
    ram         = number
    disk_volume = number
    public_ip   = bool
  })
  default = {
    name_prefix = "web"
    count       = 2
    cpu         = 2
    ram         = 2
    disk_volume = 10
    public_ip   = false
  }
}

locals {
  vm_ssh_public_key = trimspace(file(pathexpand(var.vm_ssh_public_key_path)))
  vm_metadata = {
    "ssh-keys" = "${var.vm_ssh_user}:${local.vm_ssh_public_key}"
  }
}

data "yandex_compute_image" "task2_ubuntu" {
  family = var.vm_image_family
}

resource "yandex_compute_instance" "web" {
  count = var.web_vm.count

  name        = "${var.web_vm.name_prefix}-${count.index + 1}"
  platform_id = var.vm_platform_id
  zone        = yandex_vpc_subnet.develop.zone

  resources {
    cores  = var.web_vm.cpu
    memory = var.web_vm.ram
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.task2_ubuntu.id
      type     = var.vm_boot_disk_type
      size     = var.web_vm.disk_volume
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.develop.id
    security_group_ids = [yandex_vpc_security_group.example.id]
    nat                = var.web_vm.public_ip
  }

  scheduling_policy {
    preemptible = true
  }

  metadata = local.vm_metadata

  depends_on = [yandex_compute_instance.db]
}
