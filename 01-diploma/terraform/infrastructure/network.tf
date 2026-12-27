resource "yandex_vpc_network" "diplom" {
  name = "diplom"

  labels = {
    project = "diplom"
  }
}

resource "yandex_vpc_gateway" "nat" {
  name = "diplom-nat"

  shared_egress_gateway {}
}

resource "yandex_vpc_route_table" "diplom" {
  name       = "diplom-rt"
  network_id = yandex_vpc_network.diplom.id

  static_route {
    destination_prefix = "0.0.0.0/0"
    gateway_id         = yandex_vpc_gateway.nat.id
  }
}

resource "yandex_vpc_subnet" "diplom" {
  for_each = var.subnets

  name           = "diplom-${each.key}"
  description    = "Подсеть зоны ${each.value.zone}"
  zone           = each.value.zone
  network_id     = yandex_vpc_network.diplom.id
  v4_cidr_blocks = [each.value.cidr]
  route_table_id = yandex_vpc_route_table.diplom.id

  labels = {
    project = "diplom"
  }
}
