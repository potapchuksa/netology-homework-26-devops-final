locals {
  credentials_dir = pathexpand("~/.config/diplom")
}

resource "local_sensitive_file" "service_account_key" {
  filename             = "${local.credentials_dir}/terraform-key.json"
  file_permission      = "0600"
  directory_permission = "0700"

  content = jsonencode({
    id                 = yandex_iam_service_account_key.terraform.id
    service_account_id = yandex_iam_service_account_key.terraform.service_account_id
    created_at         = yandex_iam_service_account_key.terraform.created_at
    key_algorithm      = yandex_iam_service_account_key.terraform.key_algorithm
    public_key         = yandex_iam_service_account_key.terraform.public_key
    private_key        = yandex_iam_service_account_key.terraform.private_key
  })
}

resource "local_sensitive_file" "backend_config" {
  filename             = "${local.credentials_dir}/backend.hcl"
  file_permission      = "0600"
  directory_permission = "0700"

  content = <<-EOT
    bucket     = "${yandex_storage_bucket.tfstate.bucket}"
    access_key = "${yandex_iam_service_account_static_access_key.terraform.access_key}"
    secret_key = "${yandex_iam_service_account_static_access_key.terraform.secret_key}"
  EOT
}
