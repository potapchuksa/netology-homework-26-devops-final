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

output "bastion_public_ip" {
  description = "Публичный адрес бастиона."
  value       = yandex_compute_instance.node["bastion"].network_interface[0].nat_ip_address
}

output "k8s_internal_ips" {
  description = "Внутренние адреса узлов кластера."
  value = {
    for name, node in yandex_compute_instance.node :
    name => node.network_interface[0].ip_address
    if name != "bastion"
  }
}
