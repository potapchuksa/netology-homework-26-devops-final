resource "yandex_vpc_network" "diplom" {
  name = "diplom"

  labels = {
    project = "diplom"
  }
}

resource "yandex_vpc_subnet" "diplom" {
  for_each = var.subnets

  name           = "diplom-${each.key}"
  description    = "Подсеть зоны ${each.value.zone}"
  zone           = each.value.zone
  network_id     = yandex_vpc_network.diplom.id
  v4_cidr_blocks = [each.value.cidr]

  labels = {
    project = "diplom"
  }
}
