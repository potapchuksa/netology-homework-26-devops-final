variable "auth_key_file" {
  description = "Авторизованный ключ diplom-terraform."
  type        = string
  default     = "~/.config/diplom/terraform-key.json"
}

variable "cloud_id" {
  description = "Идентификатор облака."
  type        = string
}

variable "folder_id" {
  description = "Идентификатор каталога."
  type        = string
}

variable "ssh_key" {
  description = "Публичный SSH-ключ."
  type        = string
}

variable "ssh_user" {
  description = "Пользователь SSH на виртуальных машинах."
  type        = string
  default     = "debian"
}

variable "subnets" {
  description = "Подсети кластера, по одной в каждой зоне."
  type = map(object({
    zone = string
    cidr = string
  }))
  default = {
    a = {
      zone = "ru-central1-a"
      cidr = "10.10.1.0/24"
    }
    e = {
      zone = "ru-central1-e"
      cidr = "10.10.2.0/24"
    }
    d = {
      zone = "ru-central1-d"
      cidr = "10.10.3.0/24"
    }
  }
}

variable "vm_image_family" {
  description = "Семейство образа виртуальных машин."
  type        = string
  default     = "debian-12"
}

variable "vm_platform" {
  description = "Платформа виртуальных машин."
  type        = string
  default     = "standard-v3"
}

variable "vm_cores" {
  description = "Число vCPU."
  type        = number
  default     = 2
}

variable "vm_memory" {
  description = "Память в гигабайтах."
  type        = number
  default     = 2
}

variable "vm_core_fraction" {
  description = "Гарантированная доля vCPU."
  type        = number
  default     = 20
}

variable "vm_disk_size" {
  description = "Размер загрузочного диска в гигабайтах."
  type        = number
  default     = 10
}
