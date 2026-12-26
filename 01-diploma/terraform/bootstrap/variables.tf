variable "auth_key_file" {
  description = "Авторизованный ключ, которым применяется bootstrap."
  type        = string
  default     = "~/.authorized_key.json"
}

variable "cloud_id" {
  description = "Идентификатор облака."
  type        = string
}

variable "folder_id" {
  description = "Идентификатор каталога."
  type        = string
}

variable "bucket_name" {
  description = "Имя бакета со стейтом. Должно быть уникальным на весь Yandex Cloud."
  type        = string
  default     = "potapchuksa-diplom-tfstate"
}

variable "terraform_roles" {
  description = "Роли сервисного аккаунта Terraform на каталоге."
  type        = set(string)
  default = [
    "vpc.admin",
    "compute.admin",
    "container-registry.admin",
    "storage.admin",
  ]
}
