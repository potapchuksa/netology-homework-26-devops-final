output "bucket_name" {
  description = "Бакет со стейтом основной конфигурации."
  value       = yandex_storage_bucket.tfstate.bucket
}

output "service_account_id" {
  description = "Сервисный аккаунт, от которого применяется основная конфигурация."
  value       = yandex_iam_service_account.terraform.id
}

output "access_key" {
  description = "Идентификатор статического ключа Object Storage."
  value       = yandex_iam_service_account_static_access_key.terraform.access_key
  sensitive   = true
}

output "secret_key" {
  description = "Секрет статического ключа Object Storage."
  value       = yandex_iam_service_account_static_access_key.terraform.secret_key
  sensitive   = true
}

output "service_account_key" {
  description = "JSON authorized key для YC_SERVICE_ACCOUNT_KEY_FILE."
  value = jsonencode({
    id                 = yandex_iam_service_account_key.terraform.id
    service_account_id = yandex_iam_service_account_key.terraform.service_account_id
    created_at         = yandex_iam_service_account_key.terraform.created_at
    key_algorithm      = yandex_iam_service_account_key.terraform.key_algorithm
    public_key         = yandex_iam_service_account_key.terraform.public_key
    private_key        = yandex_iam_service_account_key.terraform.private_key
  })
  sensitive = true
}
