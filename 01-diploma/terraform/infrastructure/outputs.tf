output "network_id" {
  description = "Сеть diplom."
  value       = yandex_vpc_network.diplom.id
}

output "subnets" {
  description = "Подсети по зонам."
  value = {
    for key, subnet in yandex_vpc_subnet.diplom :
    key => {
      id   = subnet.id
      zone = subnet.zone
      cidr = one(subnet.v4_cidr_blocks)
    }
  }
}
