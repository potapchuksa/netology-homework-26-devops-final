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
  default     = ""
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
    b = {
      zone = "ru-central1-b"
      cidr = "10.10.2.0/24"
    }
    d = {
      zone = "ru-central1-d"
      cidr = "10.10.3.0/24"
    }
  }
}
