resource "yandex_iam_service_account" "terraform" {
  name        = "diplom-terraform"
  description = "Terraform диплома: сеть, ВМ, реестр образов и стейт"
  folder_id   = var.folder_id
}

resource "yandex_resourcemanager_folder_iam_member" "terraform" {
  for_each = var.terraform_roles

  folder_id = var.folder_id
  role      = each.value
  member    = "serviceAccount:${yandex_iam_service_account.terraform.id}"
}

resource "yandex_iam_service_account_static_access_key" "terraform" {
  service_account_id = yandex_iam_service_account.terraform.id
  description        = "Ключ backend в Object Storage"
}

resource "yandex_iam_service_account_key" "terraform" {
  service_account_id = yandex_iam_service_account.terraform.id
  description        = "Authorized key провайдера Terraform"
  key_algorithm      = "RSA_2048"
}

resource "time_sleep" "wait_for_iam" {
  create_duration = "30s"

  depends_on = [yandex_resourcemanager_folder_iam_member.terraform]
}

resource "yandex_storage_bucket" "tfstate" {
  folder_id  = var.folder_id
  access_key = yandex_iam_service_account_static_access_key.terraform.access_key
  secret_key = yandex_iam_service_account_static_access_key.terraform.secret_key
  bucket     = var.bucket_name

  force_destroy = true
  max_size      = 524288000

  versioning {
    enabled = true
  }

  anonymous_access_flags {
    read        = false
    list        = false
    config_read = false
  }

  depends_on = [time_sleep.wait_for_iam]
}
